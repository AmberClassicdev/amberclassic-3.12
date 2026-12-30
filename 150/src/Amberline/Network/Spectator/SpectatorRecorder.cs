using System.Buffers.Binary;
using System.Diagnostics;
using Amberline.Core;
using Amberline.Network.Protocol;
using Amberline.Network.Replication;
using Amberline.Network.Sessions;

namespace Amberline.Network.Spectator;

/// <summary>What one recorder wrote (sizes in bytes, times in wall milliseconds of the match thread).</summary>
public sealed class SpectatorRecorderStatistics
{
    public int StartupChunks { get; internal set; }
    public int GameChunks { get; internal set; }
    public long Packets { get; internal set; }
    public long Skipped { get; internal set; }
    public long Heartbeats { get; internal set; }
    public long KeepAlives { get; internal set; }
    /// <summary>The packed blocks' size bound (each packet plus <see cref="SpectatorChunk.MaxOverhead"/>).</summary>
    public long BlockBytes { get; internal set; }
    public long FileBytes { get; internal set; }
    public long StartupFileBytes { get; internal set; }
    public long LargestFileBytes { get; internal set; }
    public long LargestBlockBytes { get; internal set; }
    public double RecordMilliseconds { get; internal set; }
    public double WriteMilliseconds { get; internal set; }
    public double LongestWriteMilliseconds { get; internal set; }

    public override string ToString() => FormattableString.Invariant(
        $"spectator startup-chunks={StartupChunks} game-chunks={GameChunks} packets={Packets} skipped={Skipped} heartbeats={Heartbeats} keep-alives={KeepAlives} ") +
        FormattableString.Invariant(
        $"block-bytes={BlockBytes} file-bytes={FileBytes} startup-file-bytes={StartupFileBytes} largest-file={LargestFileBytes} largest-block={LargestBlockBytes} ") +
        FormattableString.Invariant(
        $"record-ms={RecordMilliseconds:0.0} write-ms={WriteMilliseconds:0.0} longest-write-ms={LongestWriteMilliseconds:0.0}");
}

/// <summary>
/// Batch 847 (spectating S2): the game server's recorder. A spectator is not a game-server peer: the stock client started as a spectator
/// downloads the match as recorded server-to-client packets from the Platform's grid (design 845 A, B3). This class is that spectator's
/// replication view (<see cref="ReplicationObserver.ForSpectator"/>: no hero, the union of both teams' sight, the per-team masks) and its
/// transport, plus the session packets every seat gets (<see cref="DuelSession.Spectator"/>), written through S1's
/// <see cref="SpectatorRecording"/>: the start-up chunk at the start, then a game chunk every <see cref="SpectatorRecording.ChunkInterval"/>
/// of the server's monotonic time (wall time live, the virtual clock in a headless match; pauses included), and the end. It never throws
/// into the match: a failure stops the recording (one log line) and the game plays on.
/// </summary>
public sealed class SpectatorRecorder : IReplicationTransport
{
    /// <summary>Reconstruction (design 845 C4): a chunk is cut early once its packed block could pass half the client's 1 MiB inflate buffer.</summary>
    public const int ChunkBudget = 512 * 1024;

    /// <summary>
    /// 3.12: the budget of a stream with keyframes. The client counts the chunks from the keyframe's (two a minute), so a chunk cut early would put
    /// every later one in the wrong place; only the client's own buffer cuts one here.
    /// </summary>
    private const int KeyframedChunkBudget = SpectatorChunk.MaxUnpacked - 64 * 1024;

    /// <summary>
    /// The replay client adds Game.cfg <c>[TournamentPause] HeartbeatDelay</c> to its paused time for every pause packet it plays (126
    /// The client, "Pause Heartbeat Processed"; the ctor the client reads the key with the default 5.0 at
    ///, and no shipped Game.cfg sets it), so retail's stream repeated the pause every 5 s while the game stood. The recorder does the
    /// same; the players' clients get the pause once, as before.
    /// </summary>
    public const double PauseHeartbeatSeconds = 5.0;

    /// <summary>StartSpawn's opcode as the 3.12 client reads it.</summary>
    private static readonly byte StartSpawn312 = Patch312Wire.Opcode312(0x5F);

    /// <summary>
    /// The opcode of ReplayOnly_GoldEarned as the 3.12 client reads it (0xE1 in 1.0.0.150, which is S2C_OnLeaveTeamVisibility in 3.12).
    /// </summary>
    public static readonly byte GoldEarned312 = Patch312Wire.Opcode312(0xE1);

    /// <summary>A keyframe every minute, as Riot's 3.12.0.258 streams (<c>keyFrameTimeInterval</c> 60000): one for two chunks.</summary>
    public const int ChunksPerKeyframe = 2;

    /// <summary>Keyframe <paramref name="id"/>, from 1: the match as it stands (id - 1) minutes in, where chunk <see cref="KeyframeChunk"/> starts.</summary>
    public static string KeyframePath(string folder, int id = 1) =>
        Path.Combine(folder, $"keyframe-{id.ToString(System.Globalization.CultureInfo.InvariantCulture)}.bin");

    /// <summary>
    /// The first chunk of the running match (<c>startGameChunkId</c>), in a stream of <paramref name="startup"/> start-up chunks. As in Riot's
    /// 3.12.0.258 streams (3 and 5, 4 and 6), the one between holds the spawn: every client gets that from a keyframe, and one that got it from a
    /// start-up chunk as well would have each champion twice.
    /// </summary>
    public static int FirstGameChunk(int startup) => startup + 2;

    /// <summary>The first chunk to play after keyframe <paramref name="id"/>.</summary>
    public static int KeyframeChunk(int id, int startup) => FirstGameChunk(startup) + (id - 1) * ChunksPerKeyframe;

    private static readonly PlaintextPacket EndGameShape = CombatPackets.EndGame(true);

    private readonly SpectatorRecording _recording;
    private readonly string _folder;
    private readonly string _chunkKey;
    private readonly DuelSession _session;
    private readonly ReplicationDelivery _delivery;
    private readonly Func<double> _gameTime;
    private readonly Func<double> _monotonic;
    private readonly ISessionLogSink? _log;
    private readonly Patch150Units? _units;
    private readonly WorldState _world;
    private readonly Func<ReplicationView, IReadOnlyList<PlaintextPacket>> _heroState;
    private readonly Dictionary<uint, double> _goldEarned = [];
    private readonly List<SpectatorPacket> _chunk = [];
    private Keyframe? _keyframe;
    private int _keyframes;
    private long _chunkBytes;
    private double _t0;
    private float _stamp;
    private float _chunkOpenStamp;
    private double _chunkOpenedAt;
    private double? _nextHeartbeat;
    private uint _pauseClientId = uint.MaxValue;
    private bool _started, _startup, _spawning, _endSeen, _ended, _stopped, _attached;

    private SpectatorRecorder(string folder, string chunkKey, DuelSession session, ReplicationDelivery delivery, Func<double> gameTime,
        Func<double> monotonic, ISessionLogSink? log, Patch150Units? units, WorldState world,
        Func<ReplicationView, IReadOnlyList<PlaintextPacket>> heroState)
    {
        _recording = new SpectatorRecording(folder, chunkKey);
        _folder = folder;
        _chunkKey = chunkKey;
        _session = session;
        _delivery = delivery;
        _gameTime = gameTime;
        _monotonic = monotonic;
        _log = log;
        _units = units;
        _world = world;
        _heroState = heroState;
        Observer = ReplicationObserver.ForSpectator(this);
        Observer.View.Store.EveryOwnersFields = units is not null;
    }

    /// <summary>
    /// Records <paramref name="runtime"/>'s match into <paramref name="folder"/> with the chunk key the Platform handed over
    /// (<see cref="SpectatorRecording.KeyVariable"/>). A bad key or a folder that already holds a stream throws here, before the match runs.
    /// Packet times are the match's game time since the start (the HUD time 0xC9 carries): the replay client's clock is the pausable game timer
    /// (the client plays a packet once its time is reached, and goes past a packet's time only while the tournament pause holds it, the
    /// timer's scale at 0, the client), so a pause freezes both, and the heartbeats carry the paused wall time.
    /// <para>
    /// 1.0.0.150: <paramref name="clientWire150"/> writes the packets as the 1.0.0.150 client reads them (Patch150Wire.ToClient, as
    /// <see cref="MatchRuntimeNetwork"/> does for a player), so a stream for that client needs it. The checks that read a stream back with
    /// the server's own builders leave it false.
    /// </para>
    /// </summary>
    public static SpectatorRecorder Attach(MatchRuntime runtime, string folder, string chunkKey, ISessionLogSink? log = null, bool clientWire150 = false)
    {
        ArgumentNullException.ThrowIfNull(runtime);
        Patch150Units? units = null;
        if (clientWire150) MatchRuntimeNetwork.Configure150(units = new Patch150Units(), runtime);
        var recorder = new SpectatorRecorder(folder, chunkKey, runtime.Session, runtime.Delivery, () => runtime.Combat.CurrentTime,
            runtime.World.Clock.Monotonic, log, units, runtime.World, view => MatchRuntimeNetwork.BuildSpectatorState(runtime, view));
        runtime.Session.Spectator = recorder;
        return recorder;
    }

    public ReplicationObserver Observer { get; }
    public SpectatorRecorderStatistics Statistics { get; } = new();
    public bool Started => _started;
    public bool Ended => _ended;
    public bool Stopped => _stopped;

    /// <summary>The match started: the start-up chunk(s) at time 0, then the view joins the delivery. The chunk is built here, inside the catch.</summary>
    internal void Start(Func<IReadOnlyList<PlaintextPacket>> startup)
    {
        if (_started) return;
        _started = true;
        try
        {
            _t0 = _gameTime();
            _startup = true;
            foreach (var packet in startup()) Add(packet);
            if (_units is not null) CutBeforeSpawn();
            Cut();
            _startup = _spawning = false;
            _chunkOpenedAt = _monotonic();
            _delivery.AddObserver(Observer);
            _attached = true;
            Write("INFO", "spectator.recording", null);
        }
        catch (Exception error) { Stop("start", error); }
    }

    // The loading screen is the start-up chunk; the first keyframe is what follows, from StartSpawn on, and so is the chunk after it.
    private void CutBeforeSpawn()
    {
        var spawn = _chunk.FindIndex(packet => packet.Channel == LeagueProtocolConstants.CombatChannel && packet.Data[0] == StartSpawn312);
        if (spawn < 0) throw new InvalidOperationException("The start-up chunk has no StartSpawn.");
        var spawned = _chunk.GetRange(spawn, _chunk.Count - spawn);
        _chunk.RemoveRange(spawn, spawned.Count);
        Cut();
        _spawning = true;
        _chunk.AddRange(spawned);
        WriteKeyframe(spawned);
    }

    private void WriteKeyframe(IReadOnlyList<SpectatorPacket> packets)
    {
        var path = KeyframePath(_folder, _keyframes + 1);
        File.WriteAllBytes(path + ".tmp", SpectatorChunk.Seal(SpectatorChunk.Pack(packets), _chunkKey));
        File.Move(path + ".tmp", path, overwrite: true);
        _keyframes++;
    }

    /// <summary>
    /// 3.12: one keyframe in the making, the match told to a client that comes into it now. The client goes back in time through them: it clears the
    /// match, plays the newest keyframe before the time asked for and winds from there; it also joins a match through the newest one. The view is
    /// a fresh spectator's: it gets the world's baseline, then one ordinary flush shows it every unit as a returning player's, then the heroes'
    /// state. It leaves the delivery at the end of that flush, where the stream's chunk is cut too, so the next chunk goes on from it.
    /// </summary>
    private sealed class Keyframe : IReplicationTransport
    {
        private readonly SpectatorRecorder _owner;
        public List<SpectatorPacket> Packets { get; } = [];
        public Exception? Failure { get; private set; }

        public Keyframe(SpectatorRecorder owner)
        {
            _owner = owner;
            Observer = ReplicationObserver.ForSpectatorKeyframe(this);
            Observer.View.Store.EveryOwnersFields = true;
        }

        public ReplicationObserver Observer { get; }

        public void Send(PlaintextPacket packet)
        {
            if (Failure is not null) return;
            try
            {
                var (_, channel, wire) = _owner.Wire(packet, Observer.View);
                if (wire is not null) Packets.Add(new SpectatorPacket(0f, channel, wire));
            }
            catch (Exception error) { Failure = error; }
        }

        void IReplicationTransport.Flushed() => _owner.FinishKeyframe(this);
    }

    private void OpenKeyframe()
    {
        var keyframe = new Keyframe(this);
        try
        {
            foreach (var packet in _session.BuildSpectatorKeyframe(keyframe.Observer.View)) keyframe.Send(packet);
        }
        catch (Exception error)
        {
            RepeatKeyframe(error);
            CutOnTime();
            return;
        }
        _delivery.AddObserver(keyframe.Observer);
        _keyframe = keyframe;
    }

    // At the end of the flush that filled the keyframe, after the stream's own view's.
    private void FinishKeyframe(Keyframe keyframe)
    {
        _delivery.RemoveObserver(keyframe.Observer.ObserverId);
        if (_keyframe != keyframe) return;
        _keyframe = null;
        if (_ended || _stopped) return;
        try
        {
            try
            {
                foreach (var packet in _heroState(keyframe.Observer.View)) keyframe.Send(packet);
                if (keyframe.Failure is { } failure) throw failure;
                var stamp = Math.Max(_stamp, (float)Math.Max(0.0, _gameTime() - _t0));
                WriteKeyframe([.. keyframe.Packets.Select(packet => packet with { Time = stamp })]);
            }
            catch (Exception error) { RepeatKeyframe(error); }
            CutOnTime();
        }
        catch (Exception error) { Stop("keyframe", error); }
    }

    // A keyframe that cannot be made does not end the stream of those who watch: the one before stands in for it, so the numbers stay in step.
    private void RepeatKeyframe(Exception error)
    {
        File.Copy(KeyframePath(_folder, _keyframes), KeyframePath(_folder, _keyframes + 1), overwrite: true);
        _keyframes++;
        Write("WARN", "spectator.keyframe-failed", new Dictionary<string, object?>
        {
            ["keyframe"] = _keyframes,
            ["error"] = error.GetType().Name,
            ["message"] = error.Message,
        });
    }

    /// <summary>A packet every seat gets that a spectator sees too (the session's own sends).</summary>
    public void Record(PlaintextPacket packet)
    {
        if (!_started || _ended || _stopped || _startup) return;
        try { Add(packet); }
        catch (Exception error) { Stop("record", error); }
    }

    void IReplicationTransport.Send(PlaintextPacket packet) => Record(packet);

    void IReplicationTransport.Flushed()
    {
        if (!_started) return;
        if (_ended || _stopped)
        {
            Detach();
            return;
        }
        try
        {
            RecordGoldEarned();
            if (_endSeen)
            {
                Cut();
                _recording.End();
                _ended = true;
                Detach();
                Write("INFO", "spectator.ended", null);
                return;
            }
            var now = _monotonic();
            if (!_session.Paused) _nextHeartbeat = null;
            else if (_nextHeartbeat is not double due) _nextHeartbeat = now + PauseHeartbeatSeconds;
            else if (now >= due)
            {
                Add(PausePackets.Pause(_pauseClientId, Math.Max(1, (int)Math.Ceiling(_session.PauseSecondsRemaining))));
                Statistics.Heartbeats++;
            }
            if (_keyframe is not null || now - _chunkOpenedAt + 1e-9 < SpectatorRecording.ChunkInterval.TotalSeconds) return;
            // The next chunk starts a minute: it needs its keyframe, which the next flush fills. This chunk goes on until then.
            if (_units is not null && KeyframeChunk(_keyframes + 1, Statistics.StartupChunks) <= Statistics.StartupChunks + Statistics.GameChunks + 2) OpenKeyframe();
            else CutOnTime();
        }
        catch (Exception error) { Stop("chunk", error); }
    }

    /// <summary>
    /// The server stops: a match that ends without its result (every player left, a fault) ends its stream too. Without an end the client stands
    /// still at the last chunk, then closes with "Spectator data unavailable"; with one it plays to it and says "[client text]". What was played since the last cut is in the last chunk. For the match thread, after its last step.
    /// </summary>
    public void Close()
    {
        if (!_started || _ended || _stopped) return;
        try
        {
            KeepAlive();
            Cut();
            _recording.End();
            _ended = true;
            Detach();
            Write("INFO", "spectator.closed", null);
        }
        catch (Exception error) { Stop("close", error); }
    }

    // Reconstruction: a chunk is never empty (the client's GetChunk fails on one, S1); a stretch without a packet gets the clock
    // at the game time now (frozen in a pause), which is what a seat's 0xC9 would carry.
    private void KeepAlive()
    {
        if (_chunk.Count != 0) return;
        Add(SpawnPackets.GameClock(Math.Max(_stamp, (float)Math.Max(0.0, _gameTime() - _t0))));
        Statistics.KeepAlives++;
    }

    private void CutOnTime()
    {
        KeepAlive();
        // Riot's chunks keep to the half minutes: a cut a step late does not put off the next one.
        var due = _chunkOpenedAt + SpectatorRecording.ChunkInterval.TotalSeconds;
        Cut();
        if (_monotonic() - due < 1.0) _chunkOpenedAt = due;
    }

    private void Add(PlaintextPacket packet)
    {
        var started = Stopwatch.GetTimestamp();
        var (data, channel, wire) = Wire(packet, Observer.View);
        if (wire is null) return;
        Append(channel, wire);
        if (data.Length == 14 && data[0] == PausePackets.PauseOpcode && channel == LeagueProtocolConstants.CombatChannel)
        {
            _pauseClientId = BinaryPrimitives.ReadUInt32LittleEndian(data.AsSpan(5));
            _nextHeartbeat = _monotonic() + PauseHeartbeatSeconds;
        }
        if (data.Length == EndGameShape.Plaintext.Length && data[0] == EndGameShape.Plaintext.Span[0] && channel == EndGameShape.Channel)
            _endSeen = true;
        Statistics.RecordMilliseconds += Stopwatch.GetElapsedTime(started).TotalMilliseconds;
    }

    // What a view's client gets of a packet: the server's own bytes, by which the recorder knows the pause and the end of the game, and the
    // client's, which the stream holds; null when it gets none.
    private (byte[] Data, byte Channel, byte[]? Wire) Wire(PlaintextPacket packet, ReplicationView view)
    {
        // The one place every packet to the spectator passes, as MatchRuntimeNetwork.Send is a seat's: a 0xCC block carries only what this
        // client's replication store lacks; every hero's CLIENT_ONLY fields are in it for the 1.0.0.150 client only.
        if (view.Store.Process(packet, 0) is not { } processed) return ([], 0, null);
        var data = processed.Plaintext.ToArray();
        // The block format needs the 5-byte header and a channel in the marker's low nibble; the client asserts no batched packet
        // (0xFF). The server builds neither, so a skip is only counted.
        if (data.Length < 5 || data.Length - 5 > SpectatorChunk.MaxPayload || processed.Channel > 0x0F || data[0] == 0xFF)
        {
            Statistics.Skipped++;
            return (data, processed.Channel, null);
        }
        if (_units is null) return (data, processed.Channel, data);
        // A packet the client does not have is not written.
        if (Patch312Wire.ToClient(processed.Channel, data, _units) is not { } wire) return (data, processed.Channel, null);
        if (wire.Length >= 5 && wire.Length - 5 <= SpectatorChunk.MaxPayload && wire[0] != 0xFF) return (data, processed.Channel, wire);
        Statistics.Skipped++;
        return (data, processed.Channel, null);
    }

    /// <summary>
    /// ReplayOnly_GoldEarned (<see cref="GoldEarned312"/>), which only a spectator's stream has: [u8 opcode][u32 0][hero u32][f32 the gold it earned], channel 3. Riot's
    /// (97b4, October 2012, and the 3.12.0.258 replays) carries
    /// one for every income of every hero, 475 (the starting purse) first; for six of its ten heroes they add up to all that hero's mGold rose
    /// by, within 5. The four others' mGold rose by 120 to 490 more, which no such packet tells; that part is not explained.
    /// </summary>
    private void RecordGoldEarned()
    {
        if (_units is null) return;
        foreach (var hero in _world.Heroes())
        {
            var earned = hero.MatchStatistics.GoldEarned;
            var amount = (float)(earned - _goldEarned.GetValueOrDefault(hero.NetId));
            if (amount <= 0f) continue;
            _goldEarned[hero.NetId] = earned;
            var wire = new byte[13];
            wire[0] = GoldEarned312;
            BinaryPrimitives.WriteUInt32LittleEndian(wire.AsSpan(5), hero.NetId);
            BinaryPrimitives.WriteSingleLittleEndian(wire.AsSpan(9), amount);
            Append(LeagueProtocolConstants.CombatChannel, wire);
        }
    }

    private void Append(byte channel, byte[] wire)
    {
        var stamp = _startup ? 0f : Math.Max(_stamp, (float)Math.Max(0.0, _gameTime() - _t0));
        _stamp = stamp;
        if (_chunk.Count > 0 && _chunkBytes + wire.Length + SpectatorChunk.MaxOverhead > (_units is null ? ChunkBudget : KeyframedChunkBudget)) Cut();
        _chunk.Add(new SpectatorPacket(stamp, channel, wire));
        _chunkBytes += wire.Length + SpectatorChunk.MaxOverhead;
        Statistics.Packets++;
        Statistics.BlockBytes += wire.Length + SpectatorChunk.MaxOverhead;
    }

    private void Cut()
    {
        if (_chunk.Count == 0) return;
        var started = Stopwatch.GetTimestamp();
        // A chunk covers the game time from the previous cut to this one, whenever its last packet came.
        var end = _startup ? 0f : Math.Max(_stamp, (float)Math.Max(0.0, _gameTime() - _t0));
        var id = _startup && !_spawning ? _recording.AppendStartup(_chunk)
            : _recording.AppendGame(_chunk, TimeSpan.FromSeconds(Math.Max(0f, end - _chunkOpenStamp)));
        var size = new FileInfo(SpectatorRecording.ChunkPath(_folder, id)).Length;
        var elapsed = Stopwatch.GetElapsedTime(started).TotalMilliseconds;
        if (_startup && !_spawning)
        {
            Statistics.StartupChunks++;
            Statistics.StartupFileBytes += size;
        }
        else Statistics.GameChunks++;
        Statistics.FileBytes += size;
        Statistics.LargestFileBytes = Math.Max(Statistics.LargestFileBytes, size);
        Statistics.LargestBlockBytes = Math.Max(Statistics.LargestBlockBytes, _chunkBytes);
        Statistics.WriteMilliseconds += elapsed;
        Statistics.LongestWriteMilliseconds = Math.Max(Statistics.LongestWriteMilliseconds, elapsed);
        _chunk.Clear();
        _chunkBytes = 0;
        _chunkOpenStamp = end;
        _chunkOpenedAt = _monotonic();
    }

    // The view leaves the delivery once the stream is over; called from the end of a flush, whose observer list is a copy.
    private void Detach()
    {
        if (!_attached) return;
        _attached = false;
        _delivery.RemoveObserver(Observer.ObserverId);
        if (_keyframe is not { } keyframe) return;
        _keyframe = null;
        _delivery.RemoveObserver(keyframe.Observer.ObserverId);
    }

    private void Stop(string where, Exception error)
    {
        if (_stopped) return;
        _stopped = true;
        _chunk.Clear();
        // A vanished folder (a Platform restart's leftover sweep beside an orphaned game) or a full disk ends the stream; the game plays on.
        Write("WARN", "spectator.stopped", new Dictionary<string, object?>
        {
            ["at"] = where,
            ["error"] = error.GetType().Name,
            ["message"] = error.Message,
        });
    }

    private void Write(string level, string message, Dictionary<string, object?>? properties)
    {
        properties ??= new Dictionary<string, object?>();
        properties["chunks"] = Statistics.StartupChunks + Statistics.GameChunks;
        properties["file_bytes"] = Statistics.FileBytes;
        try { _log?.Write("SESSION", level, message, properties); }
        catch { /* a log sink never ends the recording */ }
    }
}

using System.Buffers.Binary;
using System.Diagnostics;
using System.Text;
using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Network.Sessions;
using Amberline.Network.Transport;
using Amberline.Server;

namespace Amberline.Tests.Network;

/// <summary>What one connection may do to the others' match: its key opens its own seat only, and no packet of its ends the match.</summary>
public static class MatchSecurityChecks
{
    private const ulong Alice = 1_000_001, Bob = 1_000_002;

    [Check("network.player-keys-are-their-own")]
    public static void KeysAreDerivedPerPlayer()
    {
        const string secret = "Abcd1234Abcd1234";
        var keys = Enumerable.Range(1_000_001, 200).Select(id => MatchKeys.ForPlayer(secret, (ulong)id)).ToArray();
        TestAssert.True(keys.All(key => key.Length == 16 && key.All(char.IsAsciiLetterOrDigit)), "a key is what the client's start takes");
        TestAssert.Equal(keys.Length, keys.Append(secret).Distinct().Count() - 1, "every player's key differs from the others' and from the secret");
        TestAssert.Equal(keys[0], MatchKeys.ForPlayer(secret, Alice), "a returning player gets the same key");
        TestAssert.False(keys[0] == MatchKeys.ForPlayer("Abcd1234Abcd1235", Alice), "another match, another key");
    }

    [Check("network.player-key-opens-one-seat", Serial = true)]
    public static void APlayersKeyOpensTheirOwnSeatOnly()
    {
        const string secret = "Abcd1234Abcd1234";
        var old = Environment.GetEnvironmentVariable("AMBERLINE_MATCH_KEY");
        var root = Path.Combine(Path.GetTempPath(), "amberline-seat-" + Guid.NewGuid().ToString("N"));
        try
        {
            Environment.SetEnvironmentVariable("AMBERLINE_MATCH_KEY", secret);
            using var logger = ServerLogger.Open(root, new StringWriter());
            using var network = new BuiltinServerMatchFactory().Create(new ServerOptions("127.0.0.1", 0, ServerOptions.DefaultPeerLimit, 8,
                ServerMatchMode.Duel, "Annie", "Orianna", 1.0, null, root, 32, Players: MatchRoster.Validate(
                    [new MatchPlayer("Alice", "Annie", Team.Order, PlayerId: (int)Alice), new MatchPlayer("Bob", "Ashe", Team.Chaos, PlayerId: (int)Bob)])), logger);
            network.Runtime.Session.CreateWorld();
            LegacyBlowfishCipher KeyOf(ulong player) => new(Encoding.ASCII.GetBytes(MatchKeys.ForPlayer(secret, player)));
            long? Seat(ulong player) => network.Runtime.Session.Participants.Single(p => p.PlayerId == player).ConnectionId;
            using var client = new LeagueEnetHost(0, 8, 8, bindHost: "127.0.0.1");
            var received = new List<LeagueEnetEvent>();
            void Pump(Func<bool> done, string what)
            {
                var watch = Stopwatch.StartNew();
                while (!done())
                {
                    if (watch.Elapsed.TotalSeconds > 10) throw new TimeoutException(what);
                    network.Pump(1);
                    for (var e = client.Service(0); e.Type != LeagueEnetEventType.None; e = client.Service(0)) received.Add(e);
                }
            }
            LeagueEnetPeer Connect()
            {
                var before = network.ConnectionIds.ToHashSet();
                var peer = client.Connect("127.0.0.1", network.Port, 8);
                Pump(() => network.ConnectionIds.Any(id => !before.Contains(id)), "connect");
                return peer;
            }

            var bob = Connect();
            bob.Send(0, SessionKeyCheck.Build(Bob, KeyOf(Bob)), LeagueEnetPacketFlags.Reliable);
            Pump(() => Seat(Bob) is not null, "Bob's own key opens Bob's seat");
            var bobs = Seat(Bob);

            // Alice's own key, the match's secret and the fixed key, each naming Bob.
            foreach (var cipher in new[] { KeyOf(Alice), new LegacyBlowfishCipher(Encoding.ASCII.GetBytes(secret)), LegacyBlowfish.CreateDefault() })
            {
                Connect().Send(0, SessionKeyCheck.Build(Bob, cipher), LeagueEnetPacketFlags.Reliable);
                Pump(() => network.ConnectionIds.Count == 1, "the wrong key is turned away");
                TestAssert.Equal(bobs, Seat(Bob), "Bob keeps the seat");
            }

            var alice = Connect();
            alice.Send(0, SessionKeyCheck.Build(Alice, KeyOf(Alice)), LeagueEnetPacketFlags.Reliable);
            Pump(() => Seat(Alice) is not null, "Alice's own key opens Alice's seat");
            // From her own seat, a key check that names Bob changes nothing.
            alice.Send(0, SessionKeyCheck.Build(Bob, KeyOf(Alice)), LeagueEnetPacketFlags.Reliable);
            for (var i = 0; i < 20; i++) { network.Pump(1); while (client.Service(0).Type != LeagueEnetEventType.None) { } }
            TestAssert.Equal(bobs, Seat(Bob), "Bob still keeps the seat");

            // Both ways under the player's own key: what the server sent Alice opens with hers, and only a packet under her key is read.
            Pump(() => received.Any(e => e.Type == LeagueEnetEventType.Receive && e.Channel == 0 && ReferenceEquals(e.Peer, alice)), "the registry answers");
            var registry = received.First(e => e.Type == LeagueEnetEventType.Receive && e.Channel == 0 && ReferenceEquals(e.Peer, alice)).Payload;
            ulong PlayerIn(LegacyBlowfishCipher cipher) => BinaryPrimitives.ReadUInt64LittleEndian(cipher.Decrypt(registry).AsSpan(8));
            TestAssert.True(PlayerIn(KeyOf(Alice)) is Alice or Bob, "the server's answer is under Alice's key");
            TestAssert.False(PlayerIn(KeyOf(Bob)) is Alice or Bob, "and not under Bob's");
            var version = new byte[40];
            version[0] = 198;
            network.Runtime.Session.ClientWire150 = false;
            network.Runtime.Session.Receive(Seat(Alice)!.Value, 1, KeyOf(Alice).Encrypt(version));
            TestAssert.True(network.Runtime.Session.Participants.Single(p => p.PlayerId == Alice).SpawnAt is not null, "a packet under Alice's key is read");
            network.Runtime.Session.Receive(bobs!.Value, 1, KeyOf(Alice).Encrypt(version));
            TestAssert.True(network.Runtime.Session.Participants.Single(p => p.PlayerId == Bob).SpawnAt is null, "one on Bob's seat under Alice's key is not");
            network.Runtime.Session.ClientWire150 = true;

            // Bob's new client takes the seat over from the old one, with Bob's key.
            var again = Connect();
            again.Send(0, SessionKeyCheck.Build(Bob, KeyOf(Bob)), LeagueEnetPacketFlags.Reliable);
            Pump(() => Seat(Bob) is { } now && now != bobs, "Bob comes back on a new connection");
        }
        finally
        {
            Environment.SetEnvironmentVariable("AMBERLINE_MATCH_KEY", old);
            if (Directory.Exists(root)) Directory.Delete(root, recursive: true);
        }
    }

    [Check("network.connections-per-address-on-the-game-port", Serial = true)]
    public static void OneAddressCannotTakeEveryPlace()
    {
        const int most = 12;
        using var server = new LeagueEnetHost(0, ServerOptions.DefaultPeerLimit, 8, bindHost: "127.0.0.1");
        using var crowd = new LeagueEnetHost(0, 32, 8, bindHost: "127.0.0.1");
        using var other = new LeagueEnetHost(0, 1, 8, bindHost: "127.0.0.2");
        var accepted = 0;
        void Pump(Func<bool> done, double seconds)
        {
            for (var watch = Stopwatch.StartNew(); !done() && watch.Elapsed.TotalSeconds < seconds;)
            {
                for (var e = server.Service(1); e.Type != LeagueEnetEventType.None; e = server.Service(0))
                    if (e.Type == LeagueEnetEventType.Connect) accepted++;
                while (crowd.Service(0).Type != LeagueEnetEventType.None) { }
                while (other.Service(0).Type != LeagueEnetEventType.None) { }
            }
        }
        for (var i = 0; i < 20; i++) crowd.Connect("127.0.0.1", server.Port, 8);
        Pump(() => accepted > most, 2);
        TestAssert.Equal(most, accepted, "one address holds at most its share of the places");
        other.Connect("127.0.0.1", server.Port, 8);
        Pump(() => accepted > most, 5);
        TestAssert.Equal(most + 1, accepted, "another address still gets in");
    }

    [Check("network.far-coordinates-do-not-end-the-match")]
    public static void FarCoordinatesAreBroughtBack()
    {
        foreach (var far in new[] { 1e30f, -1e30f, 1e12f, float.MaxValue })
        {
            var (runtime, hero) = Started("Ezreal");
            for (var slot = 0; slot < 4; slot++) runtime.Spells.RankUp(hero, slot);
            var clock = 0.0;
            void Play(byte[] packet)
            {
                runtime.Session.Receive(1, 1, NativeRequestWire.Encrypt(runtime.Cipher, packet), runtime.Dependencies.Gameplay);
                for (var step = 0; step < 15; step++)
                {
                    runtime.World.Clock.SetVirtual(clock += 1.0 / 30);
                    runtime.Session.RunSchedulers();
                    runtime.Tick(1.0 / 30);
                }
                TestAssert.True(double.IsFinite(hero.Position.X) && Math.Abs(hero.Position.X) < 20_000, $"the hero stays on the map ({hero.Position.X})");
            }
            foreach (var order in new byte[] { 2, 3, 7 }) Play(Packet(0x76, 23, hero.NetId, order, far, 6, 10, 14));
            foreach (var slot in new[] { 0, 1, 2, 3 }) Play(Packet(0xA3, 34, hero.NetId, (byte)(slot << 1), far, 6, 10, 14, 18, 22, 26));
            foreach (var slot in new[] { 0, 1 }) Play(Packet(0xA3, 34, hero.NetId, (byte)(slot << 1 | 1), far, 6, 10, 14, 18, 22, 26));
            Play(Packet(0x76, 23, hero.NetId, 2, 4000f, 6, 14));
            TestAssert.True(runtime.Session.LastGameplayAccepted, "an ordinary order is still taken");
        }
        var ordinary = Packet(0x76, 23, 7, 2, 13_999.5f, 6, 10, 14);
        TestAssert.True(DuelSession.WithBoundedPositions(ordinary).AsSpan().SequenceEqual(ordinary), "a point of the map passes unchanged");
        TestAssert.True(DuelSession.WithBoundedPositions([0x76, 1, 2]).Length == 3, "a short packet passes to its handler");
    }

    [Check("network.packet-fault-is-contained", Serial = true)]
    public static void AFaultingPacketIsDroppedAndTheMatchGoesOn()
    {
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.LoadDefault(), readySettleSeconds: 0.0);
        runtime.World.Clock.SetVirtual(0.0);
        using var network = new MatchRuntimeNetwork(runtime, new LeagueEnetHost(0, 4, 8, bindHost: "127.0.0.1"), ownsHost: true,
            log: new FaultOnTrace());
        using var client = new LeagueEnetHost(0, 4, 8, bindHost: "127.0.0.1");
        void Pump(Func<bool> done, string what)
        {
            var watch = Stopwatch.StartNew();
            while (!done())
            {
                if (watch.Elapsed.TotalSeconds > 10) throw new TimeoutException(what);
                network.Pump(1, flushDelivery: false);
                while (client.Service(0).Type != LeagueEnetEventType.None) { }
            }
        }
        long? Seat(ulong player) => runtime.Session.Participants.Single(p => p.PlayerId == player).ConnectionId;
        var peers = new Dictionary<ulong, LeagueEnetPeer>();
        foreach (ulong player in new ulong[] { 1, 2 })
        {
            peers[player] = client.Connect("127.0.0.1", network.Port, 8);
            Pump(() => network.ConnectionIds.Count == (int)player, "connect");
            peers[player].Send(0, runtime.Session.BuildKeyCheck(player), LeagueEnetPacketFlags.Reliable);
            Pump(() => Seat(player) is not null, "seat");
        }
        var log = (FaultOnTrace)Log(network);
        for (var fault = 1; fault <= MatchRuntimeNetwork.MaximumPacketFaults; fault++)
        {
            TestAssert.True(Seat(1) is not null, $"the sender is still there before fault {fault}");
            peers[1].Send(1, new byte[8], LeagueEnetPacketFlags.Reliable);
            Pump(() => log.Faults == fault, "the fault is logged");
        }
        TestAssert.True(Seat(1) is null, "a connection that keeps failing is closed");
        TestAssert.True(Seat(2) is not null, "the other player is not touched");
        var back = client.Connect("127.0.0.1", network.Port, 8);
        Pump(() => network.ConnectionIds.Count == 2, "reconnect");
        back.Send(0, runtime.Session.BuildKeyCheck(1), LeagueEnetPacketFlags.Reliable);
        Pump(() => Seat(1) is not null, "the player can come back");
    }

    private static object Log(MatchRuntimeNetwork network) => typeof(MatchRuntimeNetwork)
        .GetField("_log", System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(network)!;

    /// <summary>Throws as an incoming packet's trace is admitted: a fault in the middle of a packet's handling.</summary>
    private sealed class FaultOnTrace : ISessionLogSink
    {
        public int Faults { get; private set; }
        private bool _armed = true;

        public bool Admit(string category, string level)
        {
            if (!new StackTrace().ToString().Contains("LogIncomingPacket", StringComparison.Ordinal) || !_armed) return false;
            throw new InvalidOperationException("injected packet fault");
        }

        public void MatchCompleted(MatchResult result) { }

        public void Write(string category, string level, string message, IReadOnlyDictionary<string, object?>? properties = null)
        {
            if (message == "packet.fault") Faults++;
        }
    }

    private static (MatchRuntime Runtime, Entity Hero) Started(string champion)
    {
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.LoadDefault(), orderChampion: champion, readySettleSeconds: 0.0);
        runtime.World.Clock.SetVirtual(0.0);
        foreach (ulong player in new ulong[] { 1, 2 })
        {
            TestAssert.True(runtime.Session.Authenticate((long)player, runtime.Session.BuildKeyCheck(player)) is not null);
            runtime.Session.Spawn((long)player);
            runtime.Session.MarkReady((long)player);
        }
        TestAssert.True(runtime.Session.Start(), "the match starts");
        return (runtime, runtime.Session.Participants[0].Hero!);
    }

    private static byte[] Packet(byte opcode, int length, uint netId, byte flags, float coordinate, params int[] at)
    {
        var packet = new byte[length];
        packet[0] = opcode;
        BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(1), netId);
        packet[5] = flags;
        foreach (var offset in at) BinaryPrimitives.WriteSingleLittleEndian(packet.AsSpan(offset), coordinate);
        return packet;
    }
}

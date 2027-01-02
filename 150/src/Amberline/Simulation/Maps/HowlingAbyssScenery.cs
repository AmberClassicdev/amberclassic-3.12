using Amberline.Core;
using Amberline.Network.Protocol;

namespace Amberline.Simulation.Maps;

/// <summary>
/// The wind of the Howling Abyss: the clips of its props (<see cref="MapLevelProps.HowlingAbyss"/>), the client's "highWinds" particles and the
/// gust's sound. Source: three 3.11 ARAM spectator replays (91 gusts); the V3.12 notes name no change and no ARAM replay of 3.12 is at hand.
/// The poros' idles and the four long chains' own clips start with the match. The banner and four chains blow together: a first gust at 61 s, then
/// 20.5 to 27.8 s of strong wind and 15.3 to 20.2 s of low wind; the two chains in the middle keep a clock of their own.
/// The bridge far away breaks with the first blood (<see cref="FirstBlood"/>).
/// Reconstruction: the draw inside those bounds, taken as uniform. Left out, because their triggers are not established: the other props that
/// break (statues, long chains, the hero's tower, the cutaway), the poros that disappear, and the shorter gusts and the one-sided
/// clips (wind_low_left, wind_strong_right) that follow a broken statue.
/// </summary>
public sealed class HowlingAbyssScenery(IRandomSource random)
{
    public const string WindEffect = "Audio-Emitter_map12_highwind.troy";
    public const string WindParticles = "highWinds";
    public static readonly Position2 WindPlace = new(6536.0, 6153.0);

    private const string Prefix = "LevelProp_HA_AP_";

    private static readonly (string Prop, string Clip)[] StartClips =
    [
        ("Poro", "idle1_beam"), ("Poro2", "idle1_beam"), ("Poro1", "idle1_prop"), ("Poro3", "idle1_prop"), ("Poro4", "idle1_prop"),
        ("Poro5", "idle1_prop"), ("Poro6", "idle1_prop"),
        ("Chains_Long", "W_Wind_Strong"), ("Chains_Long3", "N_Wind_Strong"), ("Chains_Long2", "S_Wind_Strong"), ("Chains_Long1", "E_Wind_Strong"),
    ];

    /// <summary>The bridge far away: its skins are broken by its clip (0), whole (1, the one it is created with) and in ruins (2).</summary>
    public const string FarBridge = "PeriphBridge", FarBridgeCharacter = "HA_AP_PeriphBridge", FarBridgeClip = "break1";

    /// <summary>From the break to the ruins: 25.04 to 25.05 s in the three replays.</summary>
    public const double FarBridgeFallSeconds = 25.05;

    private static readonly string[] Gusting = ["BannerMidBridge", "Chains1", "Chains3", "Chains5", "Chains6"];
    private static readonly string[] Middle = ["Chains4", "Chains2"];

    private readonly Dictionary<uint, PlaintextPacket> _clips = new();
    private bool _started;
    private bool _strong;
    private bool _middleStrong;
    private double _next = 61.0;
    private double _middleNext = 8.0;
    private bool _middleStarted;
    private bool _bridgeBroken;
    private double _bridgeFallen = double.PositiveInfinity;
    private PlaintextPacket? _bridgeSkin;

    /// <summary>Sends a packet to every client.</summary>
    public Action<PlaintextPacket>? Send { get; init; }

    /// <summary>Plays a particle at a place of the map.</summary>
    public Action<string, Position2>? PlayEffect { get; init; }

    /// <summary>
    /// A champion killed another. The first time the bridge far away breaks: skin 0 and its clip at once, skin 2 when it has fallen. In the three
    /// replays that is the moment of the first kill (91.28, 186.87 and 188.80 s) and of no other. Reconstruction: a death without a champion
    /// credited leaves it standing (no replay starts with one).
    /// </summary>
    public void FirstBlood(double now)
    {
        if (_bridgeBroken) return;
        _bridgeBroken = true;
        BridgeSkin(0);
        Play(FarBridge, FarBridgeClip);
        _bridgeFallen = now + FarBridgeFallSeconds;
    }

    public void Tick(double now)
    {
        if (now >= _bridgeFallen)
        {
            _bridgeFallen = double.PositiveInfinity;
            BridgeSkin(2);
        }
        if (!_started)
        {
            _started = true;
            Send?.Invoke(LevelPropPackets.LevelParticles312(WindParticles, hidden: true));
            foreach (var (prop, clip) in StartClips) Play(prop, clip);
        }
        if (now >= _middleNext)
        {
            if (_middleStarted) _middleStrong = !_middleStrong;
            foreach (var prop in Middle) Play(prop, _middleStrong ? "wind_strong" : "wind_low");
            _middleNext = _middleStarted ? now + Length(_middleStrong) : 68.0;
            _middleStarted = true;
        }
        if (now < _next) return;
        _strong = !_strong;
        Send?.Invoke(LevelPropPackets.LevelParticles312(WindParticles, hidden: !_strong));
        foreach (var prop in Gusting) Play(prop, _strong ? "wind_strong" : "wind_low");
        if (_strong) PlayEffect?.Invoke(WindEffect, WindPlace);
        _next = now + Length(_strong);
    }

    /// <summary>What a returning client needs: the state of the wind's particles and each prop's current clip.</summary>
    public IReadOnlyList<PlaintextPacket> ReconnectState() =>
        _started
            ? [LevelPropPackets.LevelParticles312(WindParticles, hidden: !_strong), .. _bridgeSkin is { } skin ? [skin] : Array.Empty<PlaintextPacket>(), .. _clips.Values]
            : [];

    private double Length(bool strong) => strong ? random.Uniform(20.5, 27.8) : random.Uniform(15.3, 20.2);

    private void BridgeSkin(int skin)
    {
        var packet = LevelPropPackets.Skin(MapDefinitions.BuildingNetId(Prefix + FarBridge), FarBridgeCharacter, skin);
        _bridgeSkin = packet;
        Send?.Invoke(packet);
    }

    private void Play(string prop, string clip)
    {
        var netId = MapDefinitions.BuildingNetId(Prefix + prop);
        var packet = LevelPropPackets.Animation(netId, clip, 0.0f, 0.0f);
        _clips[netId] = packet;
        Send?.Invoke(packet);
    }
}

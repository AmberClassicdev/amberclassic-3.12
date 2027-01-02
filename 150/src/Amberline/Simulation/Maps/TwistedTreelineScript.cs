using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Simulation.Neutral;
using Amberline.Simulation.Spells.Bb;

namespace Amberline.Simulation.Maps;

/// <summary>
/// The new Twisted Treeline's own rules (1.0.0.150, LEVELS/Map10, <see cref="GameMaps.TwistedTreeline2012"/>): the two Shadow Altars, the
/// map's champion aura (the health relic is a camp, <see cref="RelicPlace"/>). The 1.0.0.150 client ships the altars' presentation only (the TT_Buffplat_L / TT_Buffplat_R
/// characters, the Encounters files AltarLeft.json, AltarRight.json and SpeedShrine.json that name them without a place, the TreelineLantern*
/// and TreelineMasterBuff* scripts as preloads, the tooltips and the announcer texts); Riot's rules ran in server code no release ships, so
/// this class stands in for it. Sources:
/// <list type="bullet">
/// <item>LoL wiki, page Altar (revision of 12 November 2012, the last before 1.0.0.151): "captured by simply standing on top of it for
/// roughly 8 seconds. When captured, an altar is sealed for 90 seconds"; "The amount captured decays over time (if a capture is
/// interrupted) at the same rate as it increased regardless of how many champions opposed to the capture are present. A capture can be
/// halted by having a champion opposed to the capturing team on the altar, but this only pauses the capture"; "the capturing champion
/// taking damage does not interrupt"; "Altars also give vision of themselves to both teams"; one altar +4 gold on kills, two also +10%
/// attack damage and ability power (the TreelineMasterBuffT1Left/T1Right/T2 scripts).</item>
/// <item>fontconfig_en_US (1.0.0.150): "[client text]", "[client text]",
/// OnStartMessage2Map10 "The altars will unlock in sixty seconds!" and OnStartMessage4Map10 "The altars have unlocked!".</item>
/// <item>Patch notes V1.0.0.151: "Altars now unlock at 3:00 minutes instead of 2:00"; 3.12's warning (OnStartGameMessage2) comes thirty
/// seconds before (DuelSession).</item>
/// <item>The places: the middles of the stone platforms the altar and shrine models stand on, the structure_shrine_base_02 and
/// structure_speed_shrine meshes of LEVELS/Map10/scene/room.nvr (bounding boxes of the four West meshes 4901-5755 x 6330-7184, of the
/// four East ones 9642-10497 x 6332-7185, of the two shrine floors 7273-8145 x 6409-7016).</item>
/// </list>
/// The altars' sight is Riot's (the three 1.0.0.151 Twisted Treeline spectator replays; the 151 notes change the unlock, the kill gold,
/// the brush beside the altars and the bots, not the sight): see <see cref="AltarVisionRadius"/>. It agrees with the wiki's two readings of
/// 2012 ("vision ... for the team that holds it", corrected on 10 November 2012 to "vision of themselves to both teams").
/// Reconstruction: the capture reach (<see cref="CaptureRadius"/>, the whole platform; the client data has none), that a capture counts
/// champions only, and that the opening lock starts the altars neutral. A captured altar belongs to its team until the other team captures it
/// after its lock.
/// </summary>
public sealed partial class TwistedTreelineScript
{
    /// <summary>
    /// Patch notes V1.0.0.151: "Altars now unlock at 3:00 minutes instead of 2:00". A 2018 guide still gives 3:00; no
    /// note seen between the two changes it.
    /// </summary>
    public const double AltarUnlockSeconds = 180.0;

    /// <summary>LEVELS/Map10's LevelScript of 3.12.0.258, INITIAL_TIME_TO_SPAWN: the first wave, at 75.0 s in four 3.10 replays and one of 1.0.0.151.</summary>
    public const double FirstWaveSeconds = 75.0;

    /// <summary>3.12.0.258 fontconfig, game_announcement_OnStartMessage2Map10: "[client text]" (sixty in 1.0.0.150).</summary>
    public const double AltarWarningSeconds = AltarUnlockSeconds - 30.0;

    /// <summary>"[client text]" (fontconfig, game_treeline_tip_text_altars3; the capture announcements).</summary>
    public const double AltarLockSeconds = 90.0;

    /// <summary>
    /// 3.12: one champion alone moves the meter 600 of its 20000 per tick of the altar's script, a tick every 0.2585 s: 34 ticks (twelve 3.10
    /// Twisted Treeline replays, over 60 captures by one champion, 8.78 s from the first beam to the lock; no later note touches it).
    /// Was 8 s ("roughly 8 seconds", LoL wiki, page Altar, 12 November 2012).
    /// </summary>
    public const double CaptureSeconds = 34 * AltarTickSeconds;

    /// <summary>The altar script's tick as the 3.10 replays show it (its meter, its buffs' renewals).</summary>
    public const double AltarTickSeconds = 0.2585;

    /// <summary>Each further champion of the capturing team adds a fifth (3.10 replays: 600, 720 and 840 per tick for one, two and three).</summary>
    public const double CaptureSharePerAlly = 0.2;

    /// <summary>With nobody capturing the meter goes back to its rest at half a capture's speed (3.10 replays: 300 per tick).</summary>
    public const double CaptureDecayShare = 0.5;

    /// <summary>
    /// A champion is on an altar within this reach of its middle. 3.10 replays: of 111 champions seen walking onto an altar, 101 got its buff
    /// between the last tick outside 300 and the first one inside, none that stood farther did; patch notes V1.0.0.152 name the same 300 for
    /// Evelynn. The 1.0.0.150 server has 430, a reconstruction from the platform's size.
    /// </summary>
    public const double CaptureRadius = 300.0;

    /// <summary>
    /// Patch notes V1.0.0.153: "Taking damage while capturing an altar will now cancel the capture and prevent capturing for 2 seconds."
    /// 3.10 replays: TreelineLanternCapDamage, 2 s, on the champion that was hit alone (59 of them).
    /// </summary>
    public const double CaptureDamageLockout = 2.0;

    /// <summary>
    /// The sight over an altar (AddPerceptionBubble, 25000 s, at the altar's point): a capture gives a bubble of this radius to the capturing
    /// team alone. A neutral altar gives none since V1.0.0.152 ("Neutral altars will no longer grant vision", and none in twelve 3.10 replays;
    /// the 1.0.0.151 ones had one per team from the start). Besides, each team keeps a bubble of
    /// <see cref="AltarSelfVisionRadius"/> over each altar for the whole match ("Altars also give vision of themselves to both teams", wiki,
    /// page Altar, 10 November 2012). Before 20 December 2026 both teams had 350 over both altars all match, renewed for 1 s at every step,
    /// which went to the client once with a 1 s life: the client lost the altars' sight a second after it saw them.
    /// </summary>
    public const double AltarVisionRadius = 300.0;

    /// <summary>The bubble over the altar itself that both teams keep all match (Riot's replays: radius 1, 25000 s).</summary>
    public const double AltarSelfVisionRadius = 1.0;

    /// <summary>
    /// The West altar (TT_Buffplat_L, "LeftAltar"): Riot's point in the 1.0.0.151 replays (SpawnMinion). The middle of its platform meshes in
    /// room.nvr, used before, is (5328, 6757).
    /// </summary>
    public static readonly Position2 WestAltar = new(5328.4, 6757.1);

    /// <summary>The East altar (TT_Buffplat_R, "RightAltar"): Riot's point in the 1.0.0.151 replays (room.nvr's middle: (10069, 6758)).</summary>
    public static readonly Position2 EastAltar = new(10071.5, 6761.89);

    /// <summary>
    /// The middle of the map. 1.0.0.150 had its speed shrine there (TT_SpeedShrine). In 3.12.0.258 the health relic stands on that very point
    /// (NeutralMinionSpawn camp 7, TT_Relic): the LevelScript lists TT_Relic, TT_RelicAura, TT_RelicHeal and TT_SpeedShrine_Buff, and neither
    /// TT_SpeedShrine nor its aura any more, and the relic's aura preloads the shrine's buff. So the relic replaced the shrine, which is no
    /// longer spawned. No Twisted Treeline replay of 3.12 is at hand to see it.
    /// </summary>
    public static readonly Position2 RelicPlace = new(7711.15, 6722.67);

    /// <summary>The champions' aura on this map (TreelineMasterBuff, "TwistedAura"): the passive mana regeneration.</summary>
    public const string ChampionAura = "TreelineMasterBuff";

    private const double Permanent = 25000.0;

    private readonly WorldState _world;
    private readonly BbUnitCharacterModule _unitScripts;
    private readonly ISessionLogSink? _log;
    private bool _started;
    private double _last;

    public TwistedTreelineScript(WorldState world, BbUnitCharacterModule unitScripts, ISessionLogSink? log = null)
    {
        _world = world ?? throw new ArgumentNullException(nameof(world));
        _unitScripts = unitScripts ?? throw new ArgumentNullException(nameof(unitScripts));
        _log = log;
        Altars = [new AltarState("TT_Buffplat_L", "LeftAltar", WestAltar), new AltarState("TT_Buffplat_R", "RightAltar", EastAltar)];
    }

    /// <summary>Sends a packet to every client (the capture announcements); null sends nothing.</summary>
    public Action<Amberline.Network.Protocol.PlaintextPacket>? Send { get; init; }

    /// <summary>The two altars, West then East.</summary>
    public IReadOnlyList<AltarState> Altars { get; }

    /// <summary>The tier buff of a team: TreelineMasterBuffT0, T1Left, T1Right or T2 by the altars it holds.</summary>
    public string TierOf(Team team)
    {
        var west = Altars[0].Owner == team;
        var east = Altars[1].Owner == team;
        return (west, east) switch
        {
            (true, true) => "TreelineMasterBuffT2",
            (true, false) => "TreelineMasterBuffT1Left",
            (false, true) => "TreelineMasterBuffT1Right",
            _ => "TreelineMasterBuffT0",
        };
    }

    private static readonly string[] Tiers =
        ["TreelineMasterBuffT0", "TreelineMasterBuffT1Left", "TreelineMasterBuffT1Right", "TreelineMasterBuffT2"];

    /// <summary>
    /// 3.12: puts the altars in the world, once. The match's first flush calls it before it sends anything (<c>ReplicationDelivery.CreateFirstUnits312</c>):
    /// a unit a champion brings (Lulu's Pix) would else reach the clients before the altars, whose record orders their minion table (Patch312Wire).
    /// </summary>
    public void EnsureStarted(double now)
    {
        if (_started || !double.IsFinite(now) || !_unitScripts.IsBound) return;
        _started = true;
        _last = now;
        foreach (var altar in Altars)
        {
            altar.Unit = Spawn(altar.Character, altar.Position);
            PresentCreated(altar);
            OpenAltarSight(altar);
        }
        _log?.Write("GAMEPLAY", "INFO", "treeline.start", new Dictionary<string, object?>
        {
            ["altars"] = Altars.Count(altar => altar.Unit is not null), ["unlock"] = AltarUnlockSeconds,
        });
    }

    /// <summary>One step of the match clock (<c>ProductionSimulationDriver.MapScript</c>).</summary>
    public void Tick(double now)
    {
        if (!double.IsFinite(now) || !_unitScripts.IsBound) return;
        EnsureStarted(now);
        var dt = Math.Max(0.0, now - _last);
        _last = now;
        foreach (var altar in Altars) Step(altar, now, dt);
        foreach (var hero in _world.Heroes())
        {
            if (hero.Team is not (Team.Order or Team.Chaos)) continue;
            // The aura persists through death (its stub's PersistsThroughDeath); the tier follows the team's altars, alive or dead.
            // It is hidden on the client: the 1.0.0.150 client has neither its icon (BuffTextureName TwistedAura.dds is in no client file) nor
            // a tooltip for it, and the stubs name it only as a preload of the altars' character scripts (CharScriptTT_Buffplat_L/R), so the
            // client never drew it on a champion. Shown, it is a plain blue square in the buff bar (seen in game, 19 December 2026).
            if (!Has(hero, ChampionAura))
                _unitScripts.Buffs?.Add(new BbBuffRequest(hero, hero, ChampionAura, (int)Amberline.Scripting.BuildingBlocks.Runtime.BbBuffAddType.BUFF_REPLACE_EXISTING, (int)BuffType.Aura, 1,
                    Permanent, 0.0, false, new Amberline.Scripting.BuildingBlocks.Runtime.BbTable(), HiddenOnClient: true));
            var tier = TierOf(hero.Team);
            foreach (var other in Tiers)
                if (other != tier && Has(hero, other)) _unitScripts.Buffs?.Remove(hero, other, null);
            if (!Has(hero, tier)) AddAltarBuff(hero, tier, Permanent);
        }
    }

    /// <summary>The altar's sight at the start: each team's bubble over the altar itself, no area (V1.0.0.152, <see cref="AltarVisionRadius"/>).</summary>
    private void OpenAltarSight(AltarState altar)
    {
        foreach (var team in new[] { Team.Order, Team.Chaos })
            _world.AddTimedVisionBubble(team, altar.Position, AltarSelfVisionRadius, Permanent, revealStealth: true);
    }

    /// <summary>A capture: the last holder's area bubble goes, the capturing team gets a new one.</summary>
    private void CaptureAltarSight(AltarState altar)
    {
        foreach (var bubble in altar.AreaSight.Values) _world.TryRemoveTimedVisionBubble(bubble, out _);
        altar.AreaSight.Clear();
        if (altar.Owner is Team.Order or Team.Chaos)
            altar.AreaSight[altar.Owner] = _world.AddTimedVisionBubble(altar.Owner, altar.Position, AltarVisionRadius, Permanent, revealStealth: true);
    }

    private void Step(AltarState altar, double now, double dt)
    {
        PresentTimers(altar, now);
        Reveal(altar, now);
        if (now < AltarUnlockSeconds || now < altar.LockedUntil)
        {
            // The meter runs back to its rest over the lock (3.10 replays: 60000 to 40000 in the 90 s).
            altar.Capturing = Team.Neutral;
            altar.Meter = now < altar.LockedUntil && altar.Owner is Team.Order or Team.Chaos
                ? (altar.Owner == Team.Order ? 1.0 : -1.0) * Math.Clamp((altar.LockedUntil - now) / AltarLockSeconds, 0.0, 1.0) : 0.0;
            altar.Progress = 0.0;
            altar.Capturers.Clear();
            PresentCapture(altar, []);
            return;
        }
        if (altar.WasLocked)
        {
            altar.WasLocked = false;
            altar.Meter = 0.0;
        }
        StepCapture(altar, now, dt);
        PresentCapture(altar, altar.Capturers);
    }

    /// <summary>
    /// One step of an open altar, as the twelve 3.10 replays show it. The meter goes from -1 (Chaos has it) over 0 (rest) to 1 (Order has it).
    /// A team that does not hold the altar and has a champion able to capture on it, alone, moves it to its side; both teams on it hold it still
    /// (the altar's TreelineLanternCapInterrupt); else it goes back to its rest. The champion hit while capturing is not on it for two seconds.
    /// </summary>
    private void StepCapture(AltarState altar, double now, double dt)
    {
        foreach (var hero in altar.Capturers)
        {
            if (!hero.Alive || hero.LastDamageAt < altar.CapturedAt) continue;
            altar.HitUntil[hero.NetId] = hero.LastDamageAt + CaptureDamageLockout;
            AddAltarBuff(hero, CaptureDamageBuff, CaptureDamageLockout, type: BuffType.CombatDehancer);
        }
        altar.CapturedAt = now;
        altar.Capturers.Clear();
        var order = Able(altar, Team.Order, now);
        var chaos = Able(altar, Team.Chaos, now);
        if (order.Count > 0 && chaos.Count > 0)
        {
            if (now >= altar.InterruptDue && altar.Unit is { } unit)
            {
                altar.InterruptDue = now + AltarTickSeconds;
                AddAltarBuff(unit, InterruptBuff, 1.0, renew: true);
            }
            return;
        }
        altar.InterruptDue = 0.0;
        var team = order.Count > 0 ? Team.Order : chaos.Count > 0 ? Team.Chaos : Team.Neutral;
        if (team != Team.Neutral && team != altar.Owner)
        {
            var on = team == Team.Order ? order : chaos;
            var side = team == Team.Order ? 1.0 : -1.0;
            altar.Capturers.AddRange(on);
            altar.Meter += side * (1.0 + CaptureSharePerAlly * (on.Count - 1)) * dt / CaptureSeconds;
            if (altar.Meter * side >= 1.0)
            {
                Captured(altar, team, on[0], now);
                return;
            }
        }
        else
        {
            var back = CaptureDecayShare * dt / CaptureSeconds;
            altar.Meter = Math.Abs(altar.Meter) <= back ? 0.0 : altar.Meter - Math.Sign(altar.Meter) * back;
        }
        altar.Capturing = altar.Meter > 0.0 ? Team.Order : altar.Meter < 0.0 ? Team.Chaos : Team.Neutral;
        altar.Progress = Math.Abs(altar.Meter);
    }

    private void Captured(AltarState altar, Team team, Entity capturer, double now)
    {
        // OnCaptureAltar to both teams, the capturing champion as its source (TreelineAnnouncements.AltarCaptured).
        var before = altar.Owner;
        altar.Owner = team;
        altar.LockedUntil = now + AltarLockSeconds;
        altar.WasLocked = true;
        altar.Captures++;
        altar.Capturing = Team.Neutral;
        altar.Progress = 0.0;
        altar.Meter = team == Team.Order ? 1.0 : -1.0;
        altar.Capturers.Clear();
        _log?.Write("GAMEPLAY", "INFO", "treeline.altar.captured", new Dictionary<string, object?>
        {
            ["altar"] = altar.Name, ["team"] = altar.Owner.ToString(), ["at"] = now, ["locked_until"] = altar.LockedUntil,
        });
        CaptureAltarSight(altar);
        PresentCaptured(altar, before, capturer, now);
        if (Send is { } send && TreelineAnnouncements.AltarCaptured(altar, ReferenceEquals(altar, Altars[0]) ? 0 : 1, capturer) is { } announcement) send(announcement);
    }

    private static bool On(AltarState altar, Entity hero) => hero.Alive && Math.Sqrt(
        (hero.Position.X - altar.Position.X) * (hero.Position.X - altar.Position.X) +
        (hero.Position.Z - altar.Position.Z) * (hero.Position.Z - altar.Position.Z)) <= CaptureRadius;

    /// <summary>
    /// The team's champions on the altar that count: not one hit in the last two seconds, nor a stealthed one (V1.0.0.152: "Stealthed champions
    /// can no longer capture altars") unless the altar reveals it, as an enemy altar does (<see cref="Reveal"/>).
    /// </summary>
    private List<Entity> Able(AltarState altar, Team team, double now) => _world.Heroes().Where(hero => hero.Team == team && On(altar, hero) &&
        !(altar.HitUntil.TryGetValue(hero.NetId, out var until) && now < until) &&
        (altar.Revealed.ContainsKey(hero.NetId) || !Amberline.Network.Replication.VisibilityRules.IsStealthed(hero))).ToList();

    /// <summary>
    /// A champion on an altar the enemy holds, locked or not, is shown to the holders: TreelineLanternReveal (0.5 s, renewed at every tick) with
    /// two bubbles of theirs that follow it, 400 for its surroundings and 50 that sees through stealth (3.10 replays, 333 of them; none on a
    /// neutral altar). V1.0.0.152: "Evelynn will be revealed if within 300 distance of a capturable altar (this is to allow her to capture
    /// altars without expending spell cooldowns to forcibly remove herself from stealth)."
    /// </summary>
    private void Reveal(AltarState altar, double now)
    {
        foreach (var hero in _world.Heroes())
        {
            var shown = altar.Revealed.TryGetValue(hero.NetId, out var reveal);
            if (altar.Unit is { } unit && altar.Owner is Team.Order or Team.Chaos && hero.Team is Team.Order or Team.Chaos &&
                hero.Team != altar.Owner && On(altar, hero))
            {
                if (shown && now < reveal.Renew) continue;
                AddAltarBuff(hero, RevealBuff, RevealSeconds, caster: altar.Unit, renew: true);
                altar.Revealed[hero.NetId] = new(now + AltarTickSeconds, now + RevealSeconds,
                    shown ? reveal.Area : _world.AddTimedVisionBubble(altar.Owner, hero.Position, 400.0, 20.0, anchorNetId: hero.NetId),
                    shown ? reveal.Self : _world.AddTimedVisionBubble(altar.Owner, hero.Position, 50.0, 20.0, revealStealth: true, anchorNetId: hero.NetId));
            }
            else if (shown && (now >= reveal.Until || !hero.Alive || hero.Team == altar.Owner))
            {
                altar.Revealed.Remove(hero.NetId);
                _unitScripts.Buffs?.Remove(hero, RevealBuff, null);
                _world.TryRemoveTimedVisionBubble(reveal.Area, out _);
                _world.TryRemoveTimedVisionBubble(reveal.Self, out _);
            }
        }
    }

    internal readonly record struct RevealState(double Renew, double Until, uint Area, uint Self);

    private static bool Has(Entity unit, string buff) => unit.Buffs.Any(state => string.Equals(state.Name, buff, StringComparison.OrdinalIgnoreCase));

    private Entity? Spawn(string character, Position2 at)
    {
        try
        {
            if (_unitScripts.SpawnEncounterUnit(character, at, Team.Neutral) is not { } unit) return null;
            unit.NotTargetableToAlly = true;
            unit.NotTargetableToEnemy = true;
            return unit;
        }
        catch (Exception ex) when (ex is not OutOfMemoryException)
        {
            _log?.Write("GAMEPLAY", "ERROR", "treeline.spawn.failed", new Dictionary<string, object?> { ["character"] = character, ["error"] = ex.Message });
            return null;
        }
    }

    /// <summary>One Shadow Altar: who holds it, until when it is locked, and the capture in progress.</summary>
    public sealed class AltarState(string character, string name, Position2 position)
    {
        public string Character { get; } = character;

        /// <summary>The announcer's name of the altar (OnCaptureAltar's @altar@: LeftAltar is the West altar, RightAltar the East one).</summary>
        public string Name { get; } = name;

        public Position2 Position { get; } = position;
        public Entity? Unit { get; internal set; }
        public Team Owner { get; internal set; } = Team.Neutral;
        public double LockedUntil { get; internal set; }
        public Team Capturing { get; internal set; } = Team.Neutral;

        /// <summary>The meter: 1 at Order's end, 0 at rest, -1 at Chaos's end.</summary>
        internal double Meter;

        /// <summary>The champions whose stand moves the meter now, and the time of the step that found them.</summary>
        internal readonly List<Entity> Capturers = [];
        internal double CapturedAt = double.PositiveInfinity;

        /// <summary>Until when a champion hit while capturing does not count (<see cref="CaptureDamageLockout"/>).</summary>
        internal readonly Dictionary<uint, double> HitUntil = [];
        internal readonly Dictionary<uint, RevealState> Revealed = [];
        internal double InterruptDue;
        internal bool WasLocked;

        /// <summary>The capture's share done, 0 to 1.</summary>
        public double Progress { get; internal set; }

        public int Captures { get; internal set; }

        // What the clients are shown (TwistedTreelineScript.Presentation.cs).
        /// <summary>The opening unlock has passed.</summary>
        public bool Unlocked { get; internal set; }

        /// <summary>A capture's 90 s lock is running.</summary>
        public bool Locked { get; internal set; }

        internal double LockEffectDue, OpenDue, SentMana;
        internal uint LockFx, LockFlashFx, UnlockFx, UnlockSoundFx, OwnedFx, CaptureSoundFx, LanternFx;
        internal int Lantern;

        /// <summary>The altar has opened once (UnlockSequence): its lantern shows from then on.</summary>
        internal bool Opened;
        internal readonly Dictionary<uint, uint> Beams = [];

        /// <summary>The live area bubble of the team that sees the altar's platform (<see cref="AltarVisionRadius"/>).</summary>
        internal readonly Dictionary<Team, uint> AreaSight = [];
    }
}

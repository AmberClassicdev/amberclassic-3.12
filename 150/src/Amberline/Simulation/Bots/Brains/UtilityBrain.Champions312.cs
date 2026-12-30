// Amber Classic, 3.12 line. How the bots use the spells of the ten champions 3.12 adds and of the ones it reworked, where the general rule
// (CastSpells, by targeting type) cannot tell from the client's data: spells with a second press, charged spells, stances, pulls and pushes.
using Amberline.Core;
using static Amberline.Simulation.Bots.Brains.MinimalBrain;

namespace Amberline.Simulation.Bots.Brains;

/// <summary>
/// The numbers (reaches, speeds, times) are the client's or the server scripts' (150/scripts/Spells); the moments to cast are choices, as no
/// source gives them. A champion's cast that is not named here follows the general rule.
/// </summary>
public sealed partial class UtilityBrain
{
    // --- the order the spells are learnt in ---

    /// <summary>The order of the first points and of the points after them, as slots. Raised null: the games did not agree, the general order stands.</summary>
    private sealed record SkillOrder(int[] First, int[]? Raised);

    /// <summary>
    /// Read in 48 games of 3.11 to 3.13 (Riot's replays; the number of players each row rests on is given, few for most of them). Where the games
    /// did not agree, the spell with the most points at level 13 over all of them comes first.
    /// </summary>
    private static readonly Dictionary<string, SkillOrder> SkillOrders = new(StringComparer.OrdinalIgnoreCase)
    {
        ["Aatrox"] = new([0, 1, 2], [2, 0, 1]), // 2 players, both E, Q, W
        ["Garen"] = new([0, 1, 2], [2, 0, 1]), // 2, one each of E first and Q first
        ["Jinx"] = new([0, 1, 2], [0, 1, 2]), // 9, all
        ["Karma"] = new([0, 2, 1], [0, 2, 1]), // 3, all
        ["Lissandra"] = new([0, 1, 2], [0, 1, 2]), // 1
        ["Lucian"] = new([0, 1, 2], [0, 1, 2]), // 1
        ["MasterYi"] = new([0, 1, 2], [0, 2, 1]), // 3, all
        ["Nami"] = new([0, 1, 2], [1, 0, 2]), // 3, W first in two
        ["Olaf"] = new([0, 1, 2], [0, 1, 2]), // 1
        ["Quinn"] = new([1, 0, 2], [0, 2, 1]), // 2, Q first in both
        ["Sejuani"] = new([1, 0, 2], [1, 0, 2]), // 3, one each of Q, E and W first
        ["Shyvana"] = new([1, 2, 0], [1, 2, 0]), // 1
        ["Thresh"] = new([0, 1, 2], null), // 4, no two orders alike but one
        ["Vi"] = new([1, 2, 0], [0, 1, 2]), // 5, Q first in three
        ["Zac"] = new([1, 0, 2], [2, 0, 1]), // 2, one each of E first and Q first
        ["Zed"] = new([0, 1, 2], [0, 2, 1]), // 8, all
    };

    // --- shared ---

    private bool Castable(Observation o, SpellView s) =>
        s.Ready && s.Rank > 0 && o.Time - _slotTried[s.Slot] >= 0.5 && o.Time - _slotRefused[s.Slot] >= 2.0;

    private bool Press(Observation o, int slot, Position2 point, uint target, List<BrainAction> acts)
    {
        acts.Add(BrainAction.Cast(slot, point, target));
        _slotTried[slot] = o.Time;
        Task = $"cast-{slot}";
        return true;
    }

    private bool PressSelf(Observation o, int slot, List<BrainAction> acts) => Press(o, slot, o.Self.Unit.Position, o.Self.Unit.Id, acts);

    private static UnitView? NearestFoe(Observation o, Position2 at, double within) =>
        o.Enemies.Where(e => !e.Dead && e.Kind == UnitKind.Hero && Distance(e.Position, at) < within).OrderBy(e => Distance(e.Position, at)).FirstOrDefault();

    /// <summary>Quinn's Heightened Senses shows what is around her for two seconds: pressed when the hero she hunts has just gone out of sight.</summary>
    private void HuntSenses(Observation o, List<BrainAction> acts)
    {
        var senses = o.Self.Spells.FirstOrDefault(s => s.Slot == 1);
        if (senses is not null && senses.Name.Equals("QuinnW", StringComparison.OrdinalIgnoreCase) && Castable(o, senses) &&
            Distance(_huntPoint, o.Self.Unit.Position) < 1800.0) PressSelf(o, 1, acts);
    }

    /// <summary>Going there is no gift: out of the enemy's turrets, and its side is not outnumbered by two there.</summary>
    private static bool Welcoming(Observation o, Position2 at) => !UnderEnemyTurret(o, at, 0.0) &&
        o.Enemies.Count(e => !e.Dead && e.Kind == UnitKind.Hero && Distance(e.Position, at) < 800.0) <=
        1 + o.Allies.Count(a => !a.Dead && Distance(a.Position, at) < 1000.0);

    private bool Fleeing(Observation o) => _option == Option.Retreat || o.Self.Unit.HealthFraction < 0.3;

    // --- charged spells: Vi's Vault Breaker and Zac's Elastic Slingshot ---

    private const string VaultBreaker = "ViQ", Slingshot = "ZacE";
    private double _chargeSince = -100;
    private bool _chargeGone;
    private Position2 _chargePoint;
    private bool _chargeOut;

    /// <summary>ViQ.lua: from 250 to 715 in five steps, one per quarter second.</summary>
    internal static double VaultReach(double held) => 250.0 + 93.0 * Math.Min(5.0, Math.Floor(held / 0.25));

    /// <summary>ZacE.lua: from 300 to Effect3 (1150 to 1550), evenly over Effect4 (0.9 to 1.3 s).</summary>
    internal static double SlingReach(int rank, double held) =>
        300.0 + (750.0 + 100.0 * Math.Clamp(rank, 1, 5)) * Math.Clamp(held / (0.8 + 0.1 * Math.Clamp(rank, 1, 5)), 0.0, 1.0);

    /// <summary>ZacE.lua: the leap goes at most 45 degrees (CastConeAngle) to either side of where he faced when the charge began; he does not turn while he holds it.</summary>
    internal static bool SlingOpen(Position2 from, Position2 facing, Position2 at)
    {
        var (x, z) = (at.X - from.X, at.Z - from.Z);
        var length = Math.Sqrt((x * x + z * z) * (facing.X * facing.X + facing.Z * facing.Z));
        return length < 1e-6 || (x * facing.X + z * facing.Z) / length >= Math.Cos(Math.PI / 4.0) - 1e-6;
    }

    /// <summary>
    /// The charge is held until the unit it is meant for is within the dash, then let go at where that unit will be. Vi walks on after it, slowed;
    /// any order ends Zac's charge, so he gets none. A charge begun to get away, or left without a target, goes toward its fountain, Zac's at the
    /// longest hold; when that lies outside his leap's quarter circle he walks instead, which ends the charge. True: the decision is the charge's.
    /// </summary>
    private bool HoldCharge(Observation o, List<BrainAction> acts)
    {
        var vault = o.Self.Buffs.Contains(VaultBreaker, StringComparer.OrdinalIgnoreCase);
        if (!vault && !o.Self.Buffs.Contains(Slingshot, StringComparer.OrdinalIgnoreCase)) { _chargeSince = -100; _chargeGone = false; return false; }
        var me = o.Self.Unit;
        if (me.Dead) return false;
        if (_chargeSince < 0.0) (_chargeSince, _chargeGone, _chargePoint, _chargeOut) = (o.Time, false, me.Position, _option == Option.Retreat);
        Task = "charge";
        if (_chargeGone) return true;
        var held = o.Time - _chargeSince;
        var slot = vault ? 0 : 2;
        var reach = vault ? VaultReach(held) : SlingReach(o.Self.Spells[2].Rank, held);
        var full = vault ? 1.25 : 0.8 + 0.1 * Math.Clamp(o.Self.Spells[2].Rank, 1, 5);
        // The dash stops on a champion and strikes what is in its way: Vi counts on a little more than its length.
        var near = vault ? reach + 75.0 : reach;
        bool Open(Position2 at) => vault || SlingOpen(me.Position, me.Facing, at);
        void Go(Position2 at)
        {
            acts.Add(Open(at) ? BrainAction.Release(slot, at) : BrainAction.Move(at));
            _chargeGone = true;
            Task = $"release-{slot}";
        }
        UnitView? prey = null;
        if (!_chargeOut)
            prey = Enemy(o, _focus) is { Dead: false, Kind: UnitKind.Hero } focus && Distance(focus.Position, me.Position) < 2000.0 ? focus
                : NearestFoe(o, me.Position, 1300.0) ?? (vault ? o.Monsters.Where(m => !m.Dead && m.Targetable && Distance(m.Position, me.Position) < 600.0)
                    .OrderByDescending(m => m.MaxHealth).FirstOrDefault() : null);
        if (prey is not null)
        {
            var at = prey.Position;
            for (var i = 0; i < 3; i++)
            {
                var length = Distance(me.Position, at);
                at = Predict(prey, vault ? length / 1475.0 : length / (520.0 + 0.58 * length));
            }
            _chargePoint = at;
            if (Distance(me.Position, at) <= near && Open(at)) Go(at);
            // It got away: after it only as far as that lands well, else back.
            else if (held >= full + 1.0) Go(Toward(me.Position, at, reach) is var last && Welcoming(o, last) && Distance(last, at) < 500.0 ? last : WayOut(o, reach, open: Open) ?? last);
            else if (vault) Move(o, at, acts);
            return true;
        }
        if (held >= full)
        {
            Go(WayOut(o, reach, open: Open) ?? Toward(me.Position, o.OwnFountain, reach));
            return true;
        }
        if (vault) Move(o, Toward(me.Position, o.OwnFountain, 600.0), acts);
        return true;
    }

    // --- spells with a second press, and what cannot wait for the fight's rule ---

    private Position2 _clawFrom, _clawTo, _satchelAt;
    private double _clawAt = -100, _satchelTime = -100, _valorSince = -100;

    /// <summary>Notes where Lissandra's claw flies and where Ziggs's charge lies (the acts that went out).</summary>
    private void Remember312(Observation o, BrainAction a)
    {
        var s = o.Self.Spells[a.Slot];
        var me = o.Self.Unit.Position;
        if (s.Name.Equals("LissandraE", StringComparison.OrdinalIgnoreCase) && !o.Self.Buffs.Contains("LissandraE"))
            (_clawFrom, _clawTo, _clawAt) = (me, Toward(me, a.Point, ClawLength), o.Time);
        else if (s.Name.Equals("ZiggsW", StringComparison.OrdinalIgnoreCase))
            (_satchelAt, _satchelTime) = (Distance(me, a.Point) > 1000.0 ? Toward(me, a.Point, 1000.0) : a.Point, o.Time);
    }

    /// <summary>LissandraE.lua: the claw leaves 0.25 s after the cast and flies 975 at 850.</summary>
    private const double ClawLength = 975.0, ClawSpeed = 850.0, ClawDelay = 0.25;

    private Position2 Claw(double now) =>
        Toward(_clawFrom, _clawTo, Math.Clamp((now - _clawAt - ClawDelay) * ClawSpeed, 0.0, ClawLength));

    /// <summary>
    /// Lissandra goes to her claw as it passes a hero of an all-in (within Ring of Frost's reach), or once it has flown most of its way when it
    /// was thrown to get away; Frozen Tomb on herself under a quarter of her health with an enemy champion on her. Valor strikes and goes when it
    /// kills, when he is hurt, or when nobody is left to fight. Lucian's, Garen's and Sejuani's second presses end the spell early: never.
    /// </summary>
    private bool Second312(Observation o, List<BrainAction> acts)
    {
        if (HoldCharge(o, acts)) return true;
        var me = o.Self.Unit;
        if (me.Dead || o.Self.Casting) return false;
        var kit = o.Self.Spells;
        if (kit[2].Name.Equals("LissandraE", StringComparison.OrdinalIgnoreCase))
        {
            var r = kit[Ultimate];
            if (r.Name.Equals("LissandraR", StringComparison.OrdinalIgnoreCase) && Castable(o, r) && me.HealthFraction < 0.25 && NearestFoe(o, me.Position, 550.0) is not null)
                return PressSelf(o, Ultimate, acts);
            if (o.Self.Buffs.Contains("LissandraE") && Castable(o, kit[2]) && o.Time - _clawAt is > 0.75 and < 2.5)
            {
                var claw = Claw(o.Time);
                var flown = Distance(_clawFrom, claw);
                if (Fleeing(o))
                {
                    if (NearestFoe(o, me.Position, 900.0) is { } hunter && !UnderEnemyTurret(o, claw, 0.0) && flown >= 0.85 * ClawLength &&
                        Distance(claw, hunter.Position) > Distance(me.Position, hunter.Position) + 200.0)
                        return PressSelf(o, 2, acts);
                }
                else if (_option == Option.Allin && Enemy(o, _focus) is { Dead: false, Kind: UnitKind.Hero } prey && me.HealthFraction >= 0.4 &&
                         Distance(me.Position, prey.Position) > 450.0 && Distance(claw, prey.Position) <= 350.0 && Welcoming(o, prey.Position) && DashEngage(o, prey))
                    return PressSelf(o, 2, acts);
            }
        }
        if (kit[Ultimate].Name.Equals("QuinnRFinale", StringComparison.OrdinalIgnoreCase))
        {
            if (_valorSince < 0.0) _valorSince = o.Time;
            var r = kit[Ultimate];
            if (o.Time - _valorSince >= 1.2 && Castable(o, r))
            {
                var struck = o.Enemies.Where(e => !e.Dead && e.Kind == UnitKind.Hero && e.Targetable && Distance(e.Position, me.Position) <= FinaleReach).ToList();
                var alone = NearestFoe(o, me.Position, 1500.0) is null;
                if (alone ? o.Time - _valorSince >= 5.0
                        : struck.Any(e => e.Health <= Math.Max(0.0, r.RankDamage) * 100.0 / (100.0 + Math.Max(0.0, e.Armor))) || (struck.Count > 0 && me.HealthFraction < 0.35))
                    return PressSelf(o, Ultimate, acts);
            }
        }
        else _valorSince = -100;
        return Swap(o, acts);
    }

    /// <summary>QuinnRtimeout.lua strikes within the record's CastRadius; the brain sees a hero a reaction late.</summary>
    private const double FinaleReach = 600.0;

    /// <summary>
    /// Zed trades places with a shadow (ZedW2, then ZedR2) to get away, when it stands farther from the enemies and out of their turrets, or with
    /// the one of Living Shadow to reach a hero it can kill.
    /// </summary>
    private bool Swap(Observation o, List<BrainAction> acts)
    {
        var me = o.Self.Unit;
        foreach (var (slot, name) in (ReadOnlySpan<(int, string)>)[(1, "ZedW2"), (Ultimate, "ZedR2")])
        {
            var s = o.Self.Spells[slot];
            if (!s.Name.Equals(name, StringComparison.OrdinalIgnoreCase) || !Castable(o, s)) continue;
            foreach (var (at, ult) in o.Self.Shadows)
            {
                if (ult != (slot == Ultimate) || UnderEnemyTurret(o, at, 0.0)) continue;
                var foe = NearestFoe(o, me.Position, 900.0);
                var away = foe is not null && (Fleeing(o) || UnderEnemyTurret(o, me.Position, 0.0)) && (NearestFoe(o, at, 2000.0) is not { } there ||
                    Distance(there.Position, at) > Distance(foe.Position, me.Position) + 200.0);
                var onto = slot == 1 && !Fleeing(o) && _option == Option.Allin && Enemy(o, _focus) is { Dead: false, Kind: UnitKind.Hero } prey &&
                    Distance(prey.Position, me.Position) > me.AttackRange + me.Radius + prey.Radius + 200.0 && Distance(prey.Position, at) < 250.0 &&
                    Welcoming(o, prey.Position) && DashEngage(o, prey);
                if (away || onto) return PressSelf(o, slot, acts);
            }
        }
        return false;
    }

    // --- stances: Aatrox's Blood Thirst and Blood Price, Jinx's Switcheroo! ---

    private double _stanceAt = -100;

    /// <summary>
    /// Aatrox heals (Blood Thirst) under half his health and strikes harder (Blood Price) above two thirds, one press every three seconds at most.
    /// Jinx takes her rockets for a champion out of her minigun's reach but in theirs, or with another within 150 of it, while she has the mana;
    /// else the minigun.
    /// </summary>
    private bool Stance312(Observation o, List<BrainAction> acts)
    {
        var me = o.Self.Unit;
        var w = o.Self.Spells[1];
        var price = w.Name.Equals("AatroxW2", StringComparison.OrdinalIgnoreCase);
        if (price || w.Name.Equals("AatroxW", StringComparison.OrdinalIgnoreCase))
        {
            if (!Castable(o, w) || o.Time - _stanceAt < 3.0 || !(price ? me.HealthFraction < 0.5 : me.HealthFraction > 0.65)) return false;
            _stanceAt = o.Time;
            return PressSelf(o, 1, acts);
        }
        var q = o.Self.Spells[0];
        if (!q.Name.Equals("JinxQ", StringComparison.OrdinalIgnoreCase) || !Castable(o, q) || o.Time - _stanceAt < 1.5 || o.Self.AttackWindup) return false;
        var rockets = o.Self.Buffs.Contains("JinxQ");
        // Effect3 of the record: 75 to 175 more range.
        var bonus = 50.0 + 25.0 * q.Rank;
        var gun = me.AttackRange - (rockets ? bonus : 0.0) + me.Radius;
        var foe = Enemy(o, _focus) is { Dead: false, Kind: UnitKind.Hero } focus ? focus : NearestFoe(o, me.Position, gun + bonus + 100.0);
        var want = false;
        if (foe is not null && me.Mana >= Math.Max(60.0, 0.15 * me.MaxMana) && _option != Option.Retreat)
        {
            var d = Distance(foe.Position, me.Position) - foe.Radius;
            var grouped = o.Enemies.Any(e => e.Id != foe.Id && !e.Dead && e.Kind == UnitKind.Hero && Distance(e.Position, foe.Position) < 150.0);
            want = d <= gun + bonus + 50.0 && (d > gun + (rockets ? -30.0 : 20.0) || grouped);
        }
        if (want == rockets) return false;
        _stanceAt = o.Time;
        return PressSelf(o, 0, acts);
    }

    // --- Super Mega Death Rocket! ---

    /// <summary>
    /// The damage of the rocket after <paramref name="length"/> of flight, bonus attack damage left out: Effect1 to Effect2 over its first second
    /// (1700 units), and 25, 30 or 35 percent of the missing health, physical.
    /// </summary>
    internal static double RocketDamage(SpellView r, UnitView foe, double length) =>
        (r.Amount + (r.Amount2 - r.Amount) * Math.Clamp(length / 1700.0, 0.0, 1.0) + (0.2 + 0.05 * r.Rank) * Math.Max(0.0, foe.MaxHealth - foe.Health)) *
        100.0 / (100.0 + Math.Max(0.0, foe.Armor));

    /// <summary>Thrown to kill a visible champion within 4000 (any distance for one that recalls or stands held), with no other champion in the rocket's way.</summary>
    private bool Rocket(Observation o, List<BrainAction> acts)
    {
        var r = o.Self.Spells[Ultimate];
        var me = o.Self.Unit;
        if (!r.Name.Equals("JinxRWrapper", StringComparison.OrdinalIgnoreCase) || !Castable(o, r) || o.Self.Casting || me.Dead) return false;
        foreach (var e in o.Enemies.Where(e => !e.Dead && e.Visible && e.Targetable && e.Kind == UnitKind.Hero).OrderBy(e => e.Health))
        {
            var length = Distance(e.Position, me.Position);
            if (length > 4000.0 && !e.Recalling && !e.Immobile) continue;
            if (e.UndyingFor > 0.0 || e.InvulnerableFor > 0.0 || e.Health > 0.9 * RocketDamage(r, e, length)) continue;
            // One it finishes with two attacks where it stands is not worth it.
            if (length <= me.AttackRange + me.Radius + e.Radius && e.Health <= 2.0 * Hit(me, e)) continue;
            var aim = Intercept(me.Position, e, r.CastTime, r.MissileSpeed > 0.0 ? r.MissileSpeed : 1700.0);
            // A long flight at one that walks is a guess: only within two seconds of it.
            if (length > 3000.0 && e.Path.Count > 0 && !e.Immobile) continue;
            if (o.Enemies.Any(x => x.Id != e.Id && !x.Dead && x.Kind == UnitKind.Hero && Distance(x.Position, me.Position) < length && OffLine(me.Position, aim, x.Position) < 70.0 + x.Radius)) continue;
            return Press(o, Ultimate, aim, 0u, acts);
        }
        return false;
    }

    private static double OffLine(Position2 from, Position2 to, Position2 p)
    {
        var (vx, vz) = (to.X - from.X, to.Z - from.Z);
        var len = vx * vx + vz * vz;
        var t = len > 0.0 ? Math.Clamp(((p.X - from.X) * vx + (p.Z - from.Z) * vz) / len, 0.0, 1.0) : 0.0;
        return Distance(p, new Position2(from.X + t * vx, from.Z + t * vz));
    }

    // --- the rest, in the chain of CastSpells ---

    /// <summary>
    /// Null: the general rule casts this spell. Else whether it was cast here: the ones named take their target, their point or their moment from
    /// what their script does.
    /// </summary>
    private bool? Kit312(Observation o, SpellView s, int slot, UnitView? focus, UnitView? monster, UnitView? chaser, bool escaping, List<BrainAction> acts)
    {
        var me = o.Self.Unit;
        var hero = monster is null && focus is { Kind: UnitKind.Hero, Dead: false } ? focus : null;
        var fighting = _option is Option.Trade or Option.Allin;
        switch (s.Name.ToLowerInvariant())
        {
            // Their own rules above, or never pressed: these end the spell.
            case "aatroxw" or "aatroxw2" or "jinxq" or "jinxrwrapper" or "quinnrfinale" or "zedw2" or "zedr2":
            case "garenecancel" or "lucianrdisable" or "sejuaninorthernwindsremoval":
                return false;
            // The Culling allows neither while it fires.
            case "lucianq" or "lucianw" when o.Self.Buffs.Contains("LucianR"):
                return false;
            case "lissandrae" when o.Self.Buffs.Contains("LissandraE"):
                return false;
            case "vie" when o.Self.Buffs.Contains("ViE"):
                return false;

            case "viq":
            {
                if (escaping) return null;
                if (!Castable(o, s) || me.Mana < s.ManaCost) return false;
                var reach = VaultReach(1.25) + 75.0;
                if (hero is not null)
                {
                    var d = Distance(hero.Position, me.Position);
                    if (!fighting || d > reach + 250.0 || !Welcoming(o, hero.Position)) return false;
                    if (d > me.AttackRange + me.Radius + hero.Radius + 50.0 && !DashEngage(o, hero)) return false;
                    return Press(o, slot, hero.Position, 0u, acts);
                }
                return monster is { Dead: false } && Distance(monster.Position, me.Position) <= 450.0 && me.Mana >= Tuning.ManaReserve * me.MaxMana + s.ManaCost &&
                    Press(o, slot, monster.Position, 0u, acts);
            }
            case "zace":
            {
                if (escaping || hero is null || !Castable(o, s) || me.HealthFraction < 0.4) return false;
                var d = Distance(hero.Position, me.Position);
                return d >= 400.0 && d <= SlingReach(s.Rank, 10.0) - 100.0 && _option == Option.Allin && Welcoming(o, hero.Position) && DashEngage(o, hero) &&
                    NearestFoe(o, me.Position, 350.0) is null && Press(o, slot, hero.Position, 0u, acts);
            }

            // Highlander: speed to reach a hero worth an all-in, or to get away. The general rule waited for the hero to be within a sword's reach.
            case "highlander":
                if (!Castable(o, s) || me.Mana < s.ManaCost) return false;
                if (escaping) return chaser is not null && me.HealthFraction < 0.4 && PressSelf(o, slot, acts);
                if (hero is null || _option != Option.Allin || Distance(hero.Position, me.Position) > 900.0 || !Welcoming(o, hero.Position)) return null;
                return PressSelf(o, slot, acts);

            // Living Shadow: thrown at a hero for the Shadow Slash and the Razor Shuriken it repeats, or away to follow it.
            case "zedshadowdash":
            {
                if (!Castable(o, s)) return false;
                if (escaping) return chaser is not null && me.HealthFraction < 0.4 && WayOut(o, 550.0) is { } out550 && Press(o, slot, out550, 0u, acts);
                if (hero is null || !fighting) return false;
                var (q, e) = (o.Self.Spells[0], o.Self.Spells[2]);
                var d = Distance(hero.Position, me.Position);
                bool With(SpellView x, double reach) => x.Ready && x.Rank > 0 && me.Mana >= s.ManaCost + x.ManaCost && d <= reach;
                if (!With(e, ShadowThrow + SlashReach - 50.0) && !With(q, ShadowThrow + 600.0)) return false;
                var at = Predict(hero, 0.25 + Math.Min(d, ShadowThrow) / 1600.0);
                return Press(o, slot, Distance(at, me.Position) > ShadowThrow ? Toward(me.Position, at, ShadowThrow) : at, 0u, acts);
            }
            case "zedpbaoedummy":
                if (hero is null || escaping || !Castable(o, s) || Distance(hero.Position, me.Position) <= SlashReach) return null;
                return o.Self.Shadows.Any(x => Distance(Predict(hero, 0.25), x.At) <= SlashReach - 20.0) && PressSelf(o, slot, acts);
            case "zedshuriken":
            {
                if (hero is null || escaping || !fighting || !Castable(o, s) || Distance(hero.Position, me.Position) <= 800.0) return null;
                foreach (var (from, _) in o.Self.Shadows)
                    if (Distance(hero.Position, from) <= 800.0)
                        return Press(o, slot, Intercept(from, hero, s.CastTime, 1700.0), 0u, acts);
                return null;
            }

            // Flay sweeps toward where it is aimed: behind him it pulls, ahead it pushes (ThreshE.lua, from 550 behind to 525 in front).
            case "threshe":
            {
                var struck = hero ?? chaser;
                if (struck is null) return monster is null ? false : null;
                if (!Castable(o, s) || Distance(Predict(struck, s.CastTime), me.Position) > FlayReach) return false;
                if (!fighting && !escaping && !o.Enemies.Any(x => x.AttackTarget == me.Id) || (escaping ? chaser is null : UnderEnemyTurret(o, struck.Position, 0.0))) return false;
                var push = escaping || me.HealthFraction < 0.35;
                var ahead = Predict(struck, s.CastTime);
                var d = Math.Max(1.0, Distance(ahead, me.Position));
                var side = push ? 400.0 / d : -400.0 / d;
                return Press(o, slot, new Position2(me.Position.X + (ahead.X - me.Position.X) * side, me.Position.Z + (ahead.Z - me.Position.Z) * side), 0u, acts);
            }
            // Death Leap goes to the unit the scythe holds: a champion, in a fight worth joining.
            case "threshqleap":
                return !escaping && Castable(o, s) && me.HealthFraction >= 0.45 &&
                    o.Enemies.Any(x => !x.Dead && x.Kind == UnitKind.Hero && x.Buffs.Contains("ThreshQ") && Welcoming(o, x.Position) &&
                        (_option == Option.Allin || o.Allies.Any(a => !a.Dead && Distance(a.Position, x.Position) < 900.0))) && PressSelf(o, slot, acts);

            // Tidecaller's Blessing: on the one of her side who is hitting an enemy champion, the hardest hitter first, herself included.
            case "namie":
            {
                if (!Castable(o, s) || escaping) return false;
                bool Striking(UnitView u) => o.Enemies.Any(x => !x.Dead && x.Kind == UnitKind.Hero && x.Id == u.AttackTarget && Distance(x.Position, u.Position) <= u.AttackRange + u.Radius + x.Radius + 100.0);
                var blessed = o.Allies.Where(a => !a.Dead && a.Kind == UnitKind.Hero && Distance(a.Position, me.Position) <= EffectiveRange(s)).Append(me)
                    .Where(Striking).OrderByDescending(a => a.AttackDamage).FirstOrDefault();
                return blessed is not null && Press(o, slot, blessed.Position, blessed.Id, acts);
            }

            // Heightened Senses: only during a hunt, which passes over the spells (HuntSenses).
            case "quinnw":
                return false;
            // Tag Team: Valor's speed closes on a hurt hero or takes her away.
            case "quinnr":
                if (!Castable(o, s) || monster is not null) return false;
                return ((escaping && chaser is not null && me.HealthFraction < 0.4) ||
                        (_option == Option.Allin && hero is not null && hero.HealthFraction < 0.5 && Distance(hero.Position, me.Position) < 1000.0 && Welcoming(o, hero.Position))) &&
                    PressSelf(o, slot, acts);
            case "quinne" when hero is not null && UnderEnemyTurret(o, hero.Position, 0.0):
                return false;

            // Permafrost strikes only what carries Frost.
            case "sejuaniwintersclaw":
                return o.Enemies.Concat(o.Monsters).Any(x => !x.Dead && Distance(x.Position, me.Position) < 900.0 && Frosted(x) && (x.Kind == UnitKind.Hero || monster is not null))
                    ? Castable(o, s) && !escaping && PressSelf(o, slot, acts) : false;

            // Satchel Charge: set off when a champion is in its blast (CastRadius 250); it goes off by itself after four seconds.
            case "ziggswtoggle":
                return o.Time - _satchelTime is > 0.5 and < 5.0 && Castable(o, s) && NearestFoe(o, _satchelAt, 230.0) is not null && PressSelf(o, slot, acts);

            default:
                return null;
        }
    }

    private const double ShadowThrow = 550.0, SlashReach = 290.0, FlayReach = 430.0;

    private static bool Frosted(UnitView u) => u.Buffs.Contains("SejuaniFrost") || u.Buffs.Contains("SejuaniFrostChaos");

    /// <summary>The ways out of these champions that the general rule does not know (EscapeCast: hurt, with an enemy champion within 700).</summary>
    private BrainAction? Escape312(Observation o, SpellView s, UnitView chaser)
    {
        var me = o.Self.Unit;
        switch (s.Name.ToLowerInvariant())
        {
            // Thrown toward home; Second312 follows it.
            case "lissandrae" when !o.Self.Buffs.Contains("LissandraE"):
                return WayOut(o, ClawLength) is { } claw ? BrainAction.Cast(s.Slot, claw) : null;
            case "zedshadowdash":
                return WayOut(o, ShadowThrow) is { } shadow ? BrainAction.Cast(s.Slot, shadow) : null;
            case "aatroxq":
                return WayOut(o, 650.0) is { } flight ? BrainAction.Cast(s.Slot, flight) : null;
            case "quinnr":
                return BrainAction.Cast(s.Slot, me.Position, me.Id);
            case "quinne" when chaser.Targetable && Distance(chaser.Position, me.Position) <= EffectiveRange(s) && !UnderEnemyTurret(o, chaser.Position, 0.0):
                return BrainAction.Cast(s.Slot, chaser.Position, chaser.Id);
            case "threshe" when Distance(chaser.Position, me.Position) <= FlayReach:
                return BrainAction.Cast(s.Slot, Toward(me.Position, chaser.Position, 400.0));
            default:
                return null;
        }
    }
}

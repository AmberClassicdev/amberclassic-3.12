using System.Reflection;
using Amberline.Core;
using Amberline.Simulation.Bots.Brains;

namespace Amberline.Tests.Bots;

/// <summary>3.12: how the bots use the spells of the ten champions added since 1.0.0.150 and of the reworked ones (UtilityBrain.Champions312.cs).</summary>
public static partial class BrainChecks
{
    // The options of UtilityBrain.Option: Group 0, Farm 1, Trade 2, Allin 3, Retreat 4.
    private static UtilityBrain Brain312(int option)
    {
        var brain = new UtilityBrain(0, NoHand);
        var field = typeof(UtilityBrain).GetField("_option", BindingFlags.NonPublic | BindingFlags.Instance)!;
        field.SetValue(brain, Enum.ToObject(field.FieldType, option));
        return brain;
    }

    private static SpellView Spell312(Observation o, int slot, string name)
    {
        var s = new SpellView { Slot = slot, Name = name, Rank = 1, Ready = true, Targeting = 0 };
        o.Self.Spells[slot] = s;
        return s;
    }

    private static List<BrainAction> Kit(UtilityBrain brain, Observation o, int slot, UnitView? focus, UnitView? chaser = null, bool escaping = false)
    {
        var acts = new List<BrainAction>();
        Call(brain, "Kit312", o, o.Self.Spells[slot], slot, focus, null, chaser, escaping, acts);
        return acts;
    }

    [Check("brain.utility-312-second-press-never-cuts-a-spell")]
    public static void SecondPressNeverCutsASpell()
    {
        foreach (var (slot, name) in new[] { (2, "GarenECancel"), (3, "LucianRDisable"), (1, "SejuaniNorthernWindsRemoval"), (3, "JinxRWrapper"), (0, "JinxQ"), (1, "AatroxW") })
        {
            var o = Rift(hp: 0.9, at: 1000);
            Spell312(o, slot, name);
            var foe = Hero(88, 1200, 600);
            o.Enemies.Add(foe);
            var result = Call(Brain312(3), "Kit312", o, o.Self.Spells[slot], slot, foe, null, null, false, new List<BrainAction>());
            TestAssert.True(result is false, $"{name}: not the fight's rule to press");
        }
    }

    [Check("brain.utility-312-vault-breaker-is-held-then-let-go")]
    public static void VaultBreakerIsHeldThenLetGo()
    {
        TestAssert.Near(250, UtilityBrain.VaultReach(0.1), 1e-6, "pressed: 250");
        TestAssert.Near(715, UtilityBrain.VaultReach(1.3), 1e-6, "full: 715");
        var brain = Brain312(3);
        BrainAction? Step(double time, double foeAt)
        {
            var o = Rift(hp: 0.9, at: 1000);
            o.Time = time;
            Spell312(o, 0, "ViQ");
            o.Self.Buffs.Add("ViQ");
            o.Enemies.Add(Hero(88, foeAt, 600));
            var acts = new List<BrainAction>();
            TestAssert.True(Call(brain, "Second312", o, acts) is true, "the charge has the decision");
            return acts.Cast<BrainAction?>().FirstOrDefault(a => a!.Value.Kind == BrainActionKind.Release);
        }
        TestAssert.True(Step(100.0, 1650) is null, "650 away: held");
        TestAssert.True(Step(100.5, 1650) is null, "half a second: still short");
        TestAssert.True(Step(101.1, 1650) is { Slot: 0 } let && Math.Abs(let.Point.X - 1650) < 1.0, "within the dash: let go at the hero");
        TestAssert.True(Step(101.2, 1650) is null, "once");
    }

    [Check("brain.utility-312-slingshot-gets-no-order-while-it-is-held")]
    public static void SlingshotGetsNoOrder()
    {
        TestAssert.Near(1150, UtilityBrain.SlingReach(1, 0.9), 1e-6, "rank 1, 0.9 s");
        TestAssert.Near(1550, UtilityBrain.SlingReach(5, 2.0), 1e-6, "rank 5, full");
        var brain = Brain312(3);
        List<BrainAction> Step(double time)
        {
            var o = Rift(hp: 0.9, at: 1000);
            o.Time = time;
            Spell312(o, 2, "ZacE");
            o.Self.Buffs.Add("ZacE");
            o.Enemies.Add(Hero(88, 1900, 600));
            var acts = new List<BrainAction>();
            TestAssert.True(Call(brain, "Second312", o, acts) is true, "the charge has the decision");
            return acts;
        }
        TestAssert.Equal(0, Step(100.0).Count, "held: no order, one would end the charge");
        TestAssert.Equal(0, Step(100.4).Count, "still held");
        TestAssert.True(Step(100.9).Single() is { Kind: BrainActionKind.Release, Slot: 2 }, "within its reach: let go");
    }

    [Check("brain.utility-312-slingshot-is-not-let-go-behind-him")]
    public static void SlingshotIsNotLetGoBehindHim()
    {
        var from = new Position2(1000, 600);
        var east = new Position2(1, 0);
        TestAssert.True(UtilityBrain.SlingOpen(from, east, new Position2(1700, 1290)), "44.6 degrees off");
        TestAssert.False(UtilityBrain.SlingOpen(from, east, new Position2(1700, 1320)), "45.8 degrees off");
        TestAssert.False(UtilityBrain.SlingOpen(from, east, new Position2(100, 600)), "behind");
        foreach (var behind in new[] { false, true })
        {
            var brain = Brain312(3);
            List<BrainAction> Step(double time)
            {
                var o = Rift(hp: 0.9, at: 1000);
                o.Time = time;
                o.Self.Unit.Facing = new Position2(behind ? -1 : 1, 0);
                Spell312(o, 2, "ZacE");
                o.Self.Buffs.Add("ZacE");
                o.Enemies.Add(Hero(88, 1600, 600));
                var acts = new List<BrainAction>();
                TestAssert.True(Call(brain, "Second312", o, acts) is true, "the charge has the decision");
                return acts;
            }
            TestAssert.Equal(0, Step(100.0).Count, "held");
            if (!behind)
            {
                TestAssert.True(Step(100.9).Single() is { Kind: BrainActionKind.Release, Slot: 2 }, "ahead: let go");
                continue;
            }
            TestAssert.Equal(0, Step(100.9).Count, "behind him: still held");
            TestAssert.False(Step(102.0).Any(act => act.Kind == BrainActionKind.Release && act.Point.X > 1000), "never let go at him");
        }
    }

    [Check("brain.utility-312-aatrox-and-jinx-stances")]
    public static void Stances()
    {
        bool Presses(string name, double hp)
        {
            var o = Rift(hp: hp, at: 1000);
            Spell312(o, 1, name);
            return Toggled(o).Any(a => a is { Kind: BrainActionKind.Cast, Slot: 1 });
        }
        TestAssert.True(Presses("AatroxW", 0.9), "healthy: Blood Price on");
        TestAssert.False(Presses("AatroxW", 0.4), "hurt: Blood Thirst stays");
        TestAssert.True(Presses("AatroxW2", 0.4), "hurt under Blood Price: back to Blood Thirst");
        TestAssert.False(Presses("AatroxW2", 0.9), "healthy under Blood Price: left on");

        bool Switches(double foeAt, bool rockets)
        {
            var o = Rift(hp: 0.9, at: 1000);
            (o.Self.Unit.Mana, o.Self.Unit.MaxMana, o.Self.Unit.Radius) = (300, 300, 65);
            o.Self.Unit.AttackRange = rockets ? 600 : 525;
            Spell312(o, 0, "JinxQ");
            if (rockets) o.Self.Buffs.Add("JinxQ");
            var foe = Hero(88, foeAt, 600);
            foe.Radius = 65;
            o.Enemies.Add(foe);
            return Toggled(o).Any(a => a is { Kind: BrainActionKind.Cast, Slot: 0 });
        }
        TestAssert.False(Switches(1500, false), "500 away, minigun in hand: kept");
        TestAssert.True(Switches(1715, false), "715 away: out of the minigun's reach, in the rockets'");
        TestAssert.True(Switches(1500, true), "500 away, rockets in hand: minigun");
        TestAssert.False(Switches(1715, true), "715 away, rockets in hand: kept");
    }

    [Check("brain.utility-312-flay-pulls-in-a-fight-and-pushes-in-a-flight")]
    public static void FlayPullsAndPushes()
    {
        BrainAction? Flay(int option, bool escaping)
        {
            var o = Rift(hp: 0.8, at: 4000);
            Spell312(o, 2, "ThreshE");
            var foe = Hero(88, 4300, 600);
            o.Enemies.Add(foe);
            return Kit(Brain312(option), o, 2, foe, escaping ? foe : null, escaping).Cast<BrainAction?>().FirstOrDefault();
        }
        TestAssert.True(Flay(3, false) is { Slot: 2 } pull && pull.Point.X < 4000, "all in: aimed behind him, it pulls");
        TestAssert.True(Flay(4, true) is { Slot: 2 } push && push.Point.X > 4000, "fleeing: aimed at the chaser, it pushes");
    }

    [Check("brain.utility-312-nami-blesses-the-one-who-strikes")]
    public static void NamiBlessesTheOneWhoStrikes()
    {
        var o = Rift(hp: 0.5, at: 4000);
        var s = Spell312(o, 2, "NamiE");
        (s.Targeting, s.Range, s.Flags) = (1, 800, 0x10804);
        o.Enemies.Add(Hero(88, 4700, 600));
        var ally = Ally(60, 4300, 0);
        ally.AttackRange = 550;
        o.Allies.Add(ally);
        TestAssert.Equal(0, Kit(Brain312(2), o, 2, o.Enemies[0]).Count, "nobody strikes an enemy champion: kept");
        ally.AttackTarget = 88;
        TestAssert.True(Kit(Brain312(2), o, 2, o.Enemies[0]).SingleOrDefault() is { Slot: 2, Target: 60 }, "the ally striking one gets it, not the hurt Nami");
    }

    [Check("brain.utility-312-permafrost-wants-frost")]
    public static void PermafrostWantsFrost()
    {
        var o = Rift(hp: 0.9, at: 4000);
        Spell312(o, 2, "SejuaniWintersClaw");
        var foe = Hero(88, 4300, 600);
        o.Enemies.Add(foe);
        TestAssert.Equal(0, Kit(Brain312(3), o, 2, foe).Count, "no Frost on anyone: it would strike nothing");
        foe.Buffs.Add("SejuaniFrost");
        TestAssert.Equal(1, Kit(Brain312(3), o, 2, foe).Count, "a champion with Frost: cast");
    }

    [Check("brain.utility-312-the-rocket-kills-or-stays")]
    public static void TheRocketKillsOrStays()
    {
        bool Fires(double health, double x, double? shield = null)
        {
            var o = Rift(hp: 0.9, at: 1000);
            var r = Spell312(o, 3, "JinxRWrapper");
            (r.Amount, r.Amount2, r.CastTime, r.MissileSpeed) = (125, 250, 0.6, 1700);
            var foe = Hero(88, x, health);
            foe.Visible = true;
            o.Enemies.Add(foe);
            if (shield is double at) { var other = Hero(89, at, 600); other.Visible = true; o.Enemies.Add(other); }
            var acts = new List<BrainAction>();
            return Call(new UtilityBrain(0, NoHand), "Rocket", o, acts) is true;
        }
        TestAssert.True(Fires(150, 3500), "a hero it kills 2500 away");
        TestAssert.False(Fires(600, 3500), "one it does not kill");
        TestAssert.False(Fires(150, 3500, 2200), "another champion in the rocket's way");
    }

    [Check("brain.utility-312-shadow-carries-the-slash-and-the-way-out")]
    public static void ShadowCarriesTheSlash()
    {
        var o = Rift(hp: 0.9, at: 4000);
        Spell312(o, 2, "ZedPBAOEDummy");
        var foe = Hero(88, 4600, 600);
        o.Enemies.Add(foe);
        TestAssert.Equal(0, Kit(Brain312(3), o, 2, foe).Count, "600 away and no shadow: nothing");
        o.Self.Shadows.Add((new Position2(4500, 0), false));
        TestAssert.Equal(1, Kit(Brain312(3), o, 2, foe).Count, "the shadow beside it: slashed");

        bool Swaps(double hp, double shadowAt, int option)
        {
            var w = Rift(hp: hp, at: 4000);
            Spell312(w, 1, "ZedW2");
            w.Enemies.Add(Hero(88, 4300, 600));
            w.Self.Shadows.Add((new Position2(shadowAt, 0), false));
            return Call(Brain312(option), "Second312", w, new List<BrainAction>()) is true;
        }
        TestAssert.True(Swaps(0.2, 3450, 4), "fleeing, the shadow farther from the enemy: he takes its place");
        TestAssert.False(Swaps(0.2, 4400, 4), "fleeing, the shadow beside the enemy: no");
        TestAssert.False(Swaps(0.9, 3450, 2), "nothing to flee, nobody to reach: kept");
    }

    [Check("brain.utility-312-an-area-spell-never-waits-for-a-camp")]
    public static void AnAreaSpellNeverWaitsForACamp()
    {
        BrainAction? Domain(UnitKind kind, double x)
        {
            var o = Rift(hp: 0.9, at: 1000);
            var w = Spell312(o, 1, "TrundleDesecrate");
            (w.Targeting, w.Range, w.Radius, w.Flags) = (2, 750, 750, 0x400);
            var target = Hero(88, x, 600);
            target.Kind = kind;
            return (BrainAction?)Call(Brain312(3), "Aim", o, w, target);
        }
        TestAssert.True(Domain(UnitKind.Monster, 1860) is null, "a camp 860 away: he walks up to it");
        TestAssert.True(Domain(UnitKind.Monster, 1700) is { } near && Math.Abs(near.Point.X - 1700) < 1.0, "a camp 700 away: cast on it");
        TestAssert.True(Domain(UnitKind.Hero, 1860) is { } far && Math.Abs(far.Point.X - 1747) < 1.0, "a champion 860 away: at the edge of the range");
    }

    [Check("brain.utility-312-unit-spells-only-at-what-they-take")]
    public static void UnitSpellsOnlyAtWhatTheyTake()
    {
        bool Cast(int flags, UnitKind kind)
        {
            var o = Rift(hp: 0.9, at: 1000);
            var s = Spell312(o, 1, "Wither");
            (s.Targeting, s.Range, s.Flags) = (1, 600, flags);
            var target = Hero(88, 1300, 600);
            target.Kind = kind;
            return Call(Brain312(3), "Aim", o, s, target) is not null;
        }
        const int wither = 0x14400, taunt = 0x4001C400, any = 0x1C400;
        TestAssert.True(Cast(wither, UnitKind.Hero) && Cast(taunt, UnitKind.Hero), "champions: both");
        TestAssert.False(Cast(wither, UnitKind.Monster), "Wither: no monster");
        TestAssert.False(Cast(wither, UnitKind.Minion), "Wither: no minion");
        TestAssert.True(Cast(taunt, UnitKind.Monster), "Puncturing Taunt: monsters");
        TestAssert.False(Cast(taunt, UnitKind.Minion), "Puncturing Taunt: no lane minion");
        TestAssert.True(Cast(any, UnitKind.Minion) && Cast(any, UnitKind.Monster), "a spell that takes them all");
    }

    [Check("brain.utility-312-a-whole-dash-ends-on-free-ground")]
    public static void AWholeDashEndsOnFreeGround()
    {
        double? Rolls(string name, double wallTo)
        {
            var o = Rift(hp: 0.3, at: 4000);
            var s = Spell312(o, 2, name);
            (s.Targeting, s.DisplayRange) = (6, 325);
            // A wall on the side of its fountain, from 50 away to the given distance, and all of the ground elsewhere.
            o.Walkable = p => p.X > 3950.0 || p.X < 4000.0 - wallTo;
            o.Enemies.Add(Hero(88, 4300, 600));
            return Call(Brain312(4), "DashAway", o, s) is BrainAction act ? Math.Sqrt(Math.Pow(act.Point.X - 4000.0, 2) + Math.Pow(act.Point.Z, 2)) : null;
        }
        TestAssert.True(Rolls("RivenFeint", 200) is { } over && Math.Abs(over - 250.0) < 1.0, "the wall ends before 250: Valor crosses it");
        TestAssert.True(Rolls("RivenFeint", 290) is null, "the wall ends past 250: no crossing is counted on");
        TestAssert.True(Rolls("VayneTumble", 290) is { } roll && Math.Abs(roll - 300.0) < 1.0, "Tumble goes 300");
    }

    [Check("brain.utility-312-highlander-to-reach-or-to-leave")]
    public static void HighlanderToReachOrToLeave()
    {
        bool Pressed(int option, double x, double hp = 0.9, bool escaping = false)
        {
            var o = Rift(hp: hp, at: 4000);
            Spell312(o, 3, "Highlander");
            var foe = Hero(88, x, 600);
            o.Enemies.Add(foe);
            return Kit(Brain312(option), o, 3, foe, foe, escaping).Count == 1;
        }
        TestAssert.True(Pressed(3, 4700), "an all-in, the champion 700 away");
        TestAssert.False(Pressed(3, 5100), "1100 away: too far");
        TestAssert.False(Pressed(2, 4700), "a trade: kept");
        TestAssert.True(Pressed(4, 4400, 0.3, true), "hurt and chased: to get away");
        TestAssert.False(Pressed(4, 4400, 0.8, true), "healthy: kept");
    }

    [Check("brain.utility-312-spells-learnt-in-the-replays-order")]
    public static void SpellsLearntInTheReplaysOrder()
    {
        int Learns(string champion, int q, int w, int e)
        {
            var o = Rift(hp: 0.9, at: 1000);
            o.Self.Champion = champion;
            o.Self.SkillPoints = 1;
            foreach (var (slot, rank) in new[] { (0, q), (1, w), (2, e) }) (o.Self.Spells[slot].Rank, o.Self.Spells[slot].Upgradeable) = (rank, true);
            var acts = new List<BrainAction>();
            Call(new UtilityBrain(0, NoHand), "Learn", o, acts);
            return acts.Single(a => a.Kind == BrainActionKind.Upgrade).Slot;
        }
        TestAssert.Equal(0, Learns("Zed", 0, 0, 0), "Zed: Q first");
        TestAssert.Equal(1, Learns("Zed", 1, 0, 0), "then W");
        TestAssert.Equal(0, Learns("Zed", 1, 1, 1), "Q raised first");
        TestAssert.Equal(1, Learns("Vi", 0, 0, 0), "Vi: W first");
        TestAssert.Equal(2, Learns("Aatrox", 1, 1, 1), "Aatrox: E raised first");
    }

    [Check("brain.utility-312-quinn-looks-for-the-hero-she-hunts")]
    public static void QuinnLooksForTheHeroSheHunts()
    {
        List<BrainAction> Lost(bool ready, double foeAt, string name = "QuinnW")
        {
            var brain = Brain312(1);
            for (var step = 0; step < 2; step++)
            {
                var o = Rift(hp: 0.9, at: 6000);
                o.Time = 100.0 + 0.25 * step;
                Spell312(o, 1, name).Ready = ready;
                if (step == 0) o.Enemies.Add(Hero(88, foeAt, 200));
                var acts = new List<BrainAction>();
                var hunting = Call(brain, "Hunt", o, acts) is true;
                if (step == 1)
                {
                    TestAssert.True(hunting && acts.Any(a => a.Kind == BrainActionKind.Move), "the hurt hero went out of sight: hunted");
                    return acts;
                }
                TestAssert.Equal(0, acts.Count, "in sight: no hunt");
            }
            throw new InvalidOperationException();
        }
        TestAssert.True(Lost(true, 7000).Any(a => a is { Kind: BrainActionKind.Cast, Slot: 1 }), "Heightened Senses shows where the hero went");
        TestAssert.False(Lost(false, 7000).Any(a => a.Kind == BrainActionKind.Cast), "not ready");
        TestAssert.False(Lost(true, 7000, "AsheW").Any(a => a.Kind == BrainActionKind.Cast), "another champion only walks");
    }

    [Check("brain.utility-312-every-spell-of-the-new-champions-is-known")]
    public static void EverySpellOfTheNewChampionsIsKnown()
    {
        // What the brain reads nowhere else: the damage of these is needed to know whether it kills.
        foreach (var name in new[] { "AatroxQ", "AatroxE", "AatroxR", "JinxW", "JinxE", "LissandraQ", "LissandraW", "LissandraE", "LissandraR", "LucianQ", "LucianW",
                     "LucianR", "NamiQ", "NamiW", "NamiR", "QuinnQ", "QuinnE", "QuinnValorQ", "QuinnValorE", "ThreshQ", "ThreshE", "ThreshRPenta", "ViQ", "ViR",
                     "ZacQ", "ZacW", "ZacE", "ZacR", "ZedShuriken", "ZedPBAOEDummy", "ZedUlt", "CassiopeiaPetrifyingGazeSpell" })
            TestAssert.True(SpellKnowledge.Of(name).Damage > 0.0, $"{name}: damage known");
        TestAssert.True(SpellKnowledge.Of("ThreshW").AllyShield > 0.0 && SpellKnowledge.Of("NamiW").AllyHeal > 0.0, "the lantern shields, Nami's W heals");
    }

    // The bots threw Rocket Grab, Bandage Toss and the like into the wave: the slot's record names no missile, and the line check read half its width.
    [Check("brain.utility-312-a-throw-the-first-unit-stops-waits-for-a-clear-line")]
    public static void AThrowTheFirstUnitStopsWaitsForAClearLine()
    {
        BrainAction? Throw(string name, Action<Observation, UnitView>? add = null, int targeting = 6)
        {
            var o = Lane(hp: 0.9, at: 4500);
            var s = Spell312(o, 0, name);
            (s.Targeting, s.Flags, s.Range, s.LineWidth, s.MissileSpeed, s.CastType, s.CastTime) = (targeting, 0x400, 1000, 70, 1800, 3, 0.25);
            var foe = Hero(88, 5200, 600);
            o.Enemies.Add(foe);
            add?.Invoke(o, foe);
            return (BrainAction?)Call(Brain312(2), "Aim", o, s, foe);
        }
        void Add(Observation o, uint id, double x, double z, Action<UnitView>? change = null)
        {
            var minion = Minion(id, Team.Chaos, x);
            minion.Position = new Position2(x, z);
            change?.Invoke(minion);
            o.Minions.Add(minion);
        }
        TestAssert.True(Throw("RocketGrab") is not null, "a clear line: thrown");
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 4850, 0)) is null, "a minion in front: kept");
        // The missile meets a unit within its whole width (70) plus the unit's radius (48).
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 4850, 112)) is null, "a minion the fist would graze: kept");
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 4850, 125)) is not null, "a minion beside the line: thrown");
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 5400, 0)) is not null, "a minion behind the champion: thrown");
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 4300, 0)) is not null, "a minion behind the caster: thrown");
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 4850, 0, m => m.Team = Team.Order)) is not null, "an allied minion: thrown");
        TestAssert.True(Throw("RocketGrab", (o, _) => Add(o, 20, 4850, 200, m => { m.MoveSpeed = 325; m.Path.Add(new Position2(4850, -300)); })) is null,
            "a minion that will have walked into the line: kept");
        TestAssert.True(Throw("RocketGrab", (o, _) => o.Monsters.Add(new UnitView { Id = 30, Kind = UnitKind.Monster, Team = Team.Neutral, Radius = 60,
            Health = 500, MaxHealth = 500, Position = new Position2(4850, 0) })) is null, "a camp's monster in front: kept");
        TestAssert.True(Throw("LuxLightBinding", (o, _) => Add(o, 20, 4850, 0)) is not null, "Light Binding holds two: one minion does not stop it");
        TestAssert.True(Throw("LuxLightBinding", (o, _) => { Add(o, 20, 4850, 0); Add(o, 21, 5000, 0); }) is null, "two do");
        TestAssert.True(Throw("UrgotHeatseekingMissile", (o, _) => Add(o, 20, 4850, 0)) is null, "Acid Hunter stops on a minion");
        TestAssert.True(Throw("UrgotHeatseekingMissile", (o, foe) => { Add(o, 20, 4850, 0); foe.Buffs.Add("UrgotCorrosiveDebuff"); }) is not null,
            "but follows a champion under the corrosive charge");
        TestAssert.True(Throw("SonaCrescendo", (o, _) => Add(o, 20, 4850, 0), 7) is not null, "Crescendo passes minions");
        TestAssert.True(Throw("ZyraGraspingRoots", (o, _) => Add(o, 20, 4850, 0), 7) is not null, "so do Grasping Roots");
    }

    [Check("brain.utility-312-the-missile-behind-a-slot-is-read")]
    public static void TheMissileBehindASlotIsRead()
    {
        foreach (var name in new[] { "AhriSeduce", "BandageToss", "BrandBlaze", "CaitlynEntrapment", "EzrealMysticShot", "InfectedCleaverMissileCast", "JayceShockBlast",
                     "KhazixW", "LuxLightBinding", "MissileBarrage", "NautilusAnchorDrag", "RocketGrab", "RumbleGrenade", "UrgotHeatseekingMissile" })
        {
            var view = new SpellView { Name = name };
            Flights312.Fill(view);
            TestAssert.True(view is { CastType: 3, LineWidth: > 0.0, MissileSpeed: > 0.0 and < 10000.0 }, $"{name}: a line, its speed {view.MissileSpeed}, its width {view.LineWidth}");
        }
    }
}

using Amberline.Core;
using Amberline.Simulation.Bots.Brains;

namespace Amberline.Tests.Bots;

/// <summary>Owner, 22 December 2026: Elise, Wukong, Nautilus and Diana jungle as their players did in Riot's games (UtilityBrain.Jungle150.cs).</summary>
public static partial class BrainChecks
{
    private static Observation JungleOf(string champion)
    {
        var o = Rift(hp: 1.0, at: 1000);
        o.Time = 300;
        o.Jungler = true;
        o.Self.Champion = champion;
        o.Self.UsesMana = true;
        o.Self.Unit.MaxMana = o.Self.Unit.Mana = 400;
        string[] names = champion switch
        {
            "Elise" => ["EliseHumanQ", "EliseHumanW", "EliseHumanE", "EliseR"],
            "MonkeyKing" => ["MonkeyKingDoubleAttack", "MonkeyKingDecoy", "MonkeyKingNimbus", "MonkeyKingSpinToWin"],
            "Diana" => ["DianaArc", "DianaOrbs", "DianaVortex", "DianaTeleport"],
            _ => ["NautilusAnchorDrag", "NautilusPiercingGaze", "NautilusSplashZone", "NautilusGrandLine"],
        };
        for (var i = 0; i < 4; i++)
        {
            var s = o.Self.Spells[i];
            s.Name = names[i]; s.Rank = 1; s.Ready = true; s.Flags = 0x1C400;
            s.ManaCost = i < 3 ? 60 : 0;
        }
        return o;
    }

    /// <summary>The form Elise takes on a camp's monster this decision: "spider", "human" or "stay".</summary>
    private static string Form(UtilityBrain brain, Observation o, UnitView monster)
    {
        var acts = new List<BrainAction>();
        o.Monsters.Add(monster);
        var name = o.Self.Spells[3].Name;
        var decided = (bool?)Call(brain, "EliseCamp", o, o.Self.Spells[3], 3, monster, acts);
        if (decided is null) return "none";
        if (decided == false) return "stay";
        TestAssert.True(acts is [{ Kind: BrainActionKind.Cast, Slot: 3 }], "her R");
        return name == "EliseR" ? "spider" : "human";
    }

    [Check("brain.utility-150-jungle-elise-forms")]
    public static void JungleEliseOpensHumanAndFinishesAsASpider()
    {
        Observation Human(bool opened, double mana = 400)
        {
            var o = JungleOf("Elise");
            o.Self.Unit.Mana = mana;
            o.Self.Spells[0].Ready = o.Self.Spells[1].Ready = !opened;
            return o;
        }
        Observation Spider(double mana = 400)
        {
            var o = JungleOf("Elise");
            o.Self.Unit.Mana = mana;
            (o.Self.Spells[0].Name, o.Self.Spells[1].Name, o.Self.Spells[2].Name, o.Self.Spells[3].Name) = ("EliseSpiderQCast", "EliseSpiderW", "EliseSpiderEInitial", "EliseRSpider");
            foreach (var s in o.Self.Spells) s.ManaCost = 0;
            return o;
        }
        UtilityBrain Brain(double thrownW = -100, double turned = -100, double opening = 120)
        {
            var brain = new UtilityBrain(0, NoHand);
            GetField<double[]>(brain, "_slotTried")[1] = thrownW;
            SetField(brain, "_formSwap150", turned);
            SetField(brain, "_eliseOpening", opening);
            return brain;
        }
        UnitView Wolf(double health = 550, double x = 1300) => Camp(500, 2, x, 0, health);

        TestAssert.Equal("stay", Form(Brain(), Human(opened: false), Wolf()), "human while her Q and W are ready");
        TestAssert.Equal("spider", Form(Brain(thrownW: 297), Human(opened: true), Wolf()), "both spent and landed: spider");
        TestAssert.Equal("stay", Form(Brain(thrownW: 299.5), Human(opened: true), Wolf()), "not before Volatile Spiderling has hit and readied a spiderling");
        TestAssert.Equal("spider", Form(Brain(), Human(opened: false, mana: 30), Wolf()), "without the mana of her opening she fights as a spider");
        TestAssert.Equal("stay", Form(Brain(thrownW: 297), Human(opened: true), Wolf(x: 2200)), "not out of Venomous Bite's reach");

        TestAssert.Equal("human", Form(Brain(turned: 280), Spider(), Wolf()), "a new camp: human again for the opening");
        var hurt = Wolf(); hurt.Health = 300;
        TestAssert.Equal("stay", Form(Brain(turned: 280), Spider(), hurt), "a camp under way is finished as a spider");
        TestAssert.Equal("stay", Form(Brain(turned: 280), Spider(mana: 100), Wolf()), "a new camp without the mana: still a spider");
        TestAssert.Equal("stay", Form(Brain(turned: 297), Spider(), Wolf()), "her human spells are still coming back");

        var lane = Human(opened: true); lane.Jungler = false;
        TestAssert.Equal("none", Form(Brain(), lane, Wolf()), "an Elise in a lane keeps her other rules");
        TestAssert.Equal("none", Form(new UtilityBrain(0, NoHand with { JungleHabits = false }), Human(opened: true), Wolf()), "switched off");
    }

    [Check("brain.utility-150-jungle-spells-kept-from-camps")]
    public static void JungleSpellsKeptFromCamps()
    {
        string Kept(Observation o, UtilityBrain? brain = null) => string.Concat(Enumerable.Range(0, 4)
            .Where(i => (bool)Call(brain ?? new UtilityBrain(0, NoHand), "KeptFromCamps", o, o.Self.Spells[i])!).Select(i => "QWER"[i]));
        TestAssert.Equal("E", Kept(JungleOf("Elise")), "Cocoon is for champions");
        TestAssert.Equal("W", Kept(JungleOf("MonkeyKing")), "so is Decoy");
        TestAssert.Equal("Q", Kept(JungleOf("Nautilus")), "and Dredge Line");
        TestAssert.Equal("E", Kept(JungleOf("Diana")), "and Moonfall");
        TestAssert.Equal("", Kept(JungleOf("MonkeyKing"), new UtilityBrain(0, NoHand with { JungleHabits = false })), "switched off");
        TestAssert.Equal("", Kept(JungleOf("Jax")), "no other jungler is concerned");
    }

    [Check("brain.utility-150-jungle-skill-order")]
    public static void JungleSkillOrder()
    {
        string Order(string champion)
        {
            var ranks = new int[4];
            var order = "";
            for (var level = 1; level <= 9; level++)
            {
                var o = JungleOf(champion);
                o.Self.SkillPoints = 1;
                for (var i = 0; i < 4; i++)
                {
                    o.Self.Spells[i].Rank = ranks[i];
                    o.Self.Spells[i].Upgradeable = i == 3 ? level >= 6 && ranks[3] == 0 : ranks[i] < Math.Min(5, (level + 1) / 2);
                }
                var acts = new List<BrainAction>();
                Call(new UtilityBrain(0, NoHand), "Learn", o, acts);
                ranks[acts[0].Slot]++;
                order += "QWER"[acts[0].Slot];
            }
            return order;
        }
        TestAssert.Equal("WQEWWRWQW", Order("Elise"), "Elise: W, Q, E, then W");
        TestAssert.Equal("EQWEEREQE", Order("MonkeyKing"), "Wukong: E, Q, W, then E");
        TestAssert.Equal("WEQEEREWE", Order("Nautilus"), "Nautilus: W, E, Q, then E");
        TestAssert.Equal("WQEQQRQWQ", Order("Diana"), "Diana: W, Q, E, then Q");
    }

    [Check("brain.utility-150-jungle-wukong-opens-at-blue")]
    public static void JungleWukongOpensAtBlue()
    {
        Position2 Opening(string champion, double hp = 1.0, bool smite = true)
        {
            var o = JungleOf(champion);
            o.Time = 100;
            o.Self.Unit.Level = 1;
            o.Self.Unit.MoveSpeed = 340;
            o.Self.Unit.Health = hp * 600;
            o.Self.Summoners[0].Name = "SummonerSmite";
            o.Self.Summoners[0].Ready = smite;
            foreach (var s in o.Self.Spells) s.Rank = 0;
            o.Camps.Add(new CampView { Index = 1, Position = new Position2(-2000, -6000), Own = true });
            o.Camps.Add(new CampView { Index = 2, Position = new Position2(2000, -3000), Own = true });
            return Run(new UtilityBrain(0, NoHand), o).First(a => a.Kind == BrainActionKind.Move).Point;
        }
        TestAssert.True(Opening("MonkeyKing").Z < -5500, "Wukong opens at his blue with Smite");
        TestAssert.True(Opening("MonkeyKing", smite: false).Z > -3500, "not without Smite");
        TestAssert.True(Opening("Elise").Z < -5500, "3.12: every jungler opens at its blue, as Riot's players did");
    }

    [Check("brain.utility-312-jungle-waits-for-its-first-small-camp")]
    public static void JunglerWaitsForACampNotUpYet()
    {
        // A game of 28 December 2026: Sejuani at her wolves at 1:56 took them for cleared (they come at 2:05) and walked round four empty camps.
        Observation At(double time, double first)
        {
            var o = JungleOf("Sejuani");
            o.Time = time;
            o.Self.Unit.MoveSpeed = 340;
            o.Self.Unit.Position = new Position2(2000, -3000);
            o.Self.Unit.MaxHealth = o.Self.Unit.Health = 1500;
            o.Self.Unit.AttackDamage = 90;
            o.Self.Unit.Armor = 40;
            o.Camps.Add(new CampView { Index = 2, Position = new Position2(2000, -3000), Own = true, FirstAt = first });
            o.Camps.Add(new CampView { Index = 5, Position = new Position2(6000, -4000), Own = true, FirstAt = first });
            return o;
        }
        bool Leaves(double first)
        {
            var brain = new UtilityBrain(0, NoHand);
            for (var t = 116.0; t < 124.0; t += 0.5)
                if (Run(brain, At(t, first)).Any(a => a.Kind == BrainActionKind.Move && a.Point.X > 3500)) return true;
            return false;
        }
        TestAssert.False(Leaves(125.0), "stays at the camp that comes up at 2:05");
        TestAssert.True(Leaves(0.0), "a camp that has been up and is empty is left");
    }

    [Check("brain.utility-312-smite-damage")]
    public static void SmiteDealsWhatTheClientSays()
    {
        TestAssert.Equal(490.0, UtilityBrain.SmiteDamage(1), "level 1");
        TestAssert.Equal(1000.0, UtilityBrain.SmiteDamage(18), "level 18");
    }

    [Check("brain.utility-312-jungle-finishes-a-camp-nearly-down")]
    public static void JunglerFinishesACampNearlyDown()
    {
        // The same game: four camps left at 30 % of her health, the last with one monster almost dead.
        string Task(double left, bool enemy)
        {
            var brain = new UtilityBrain(0, NoHand);
            Observation At(double time, double hp, double golem)
            {
                var o = JungleOf("Sejuani");
                o.Time = time;
                o.Self.Unit.MaxHealth = 700;
                o.Self.Unit.Health = hp * 700;
                o.Self.Unit.Position = new Position2(-1900, -5900);
                foreach (var s in o.Self.Spells) s.Ready = false;
                o.Camps.Add(new CampView { Index = 1, Position = new Position2(-2000, -6000), Own = true });
                var m = Camp(301, 1, -2000, -6000);
                m.Health = golem;
                m.AttackTarget = o.Self.Unit.Id;
                o.Monsters.Add(m);
                if (enemy) o.Enemies.Add(new UnitView { Id = 77, Kind = UnitKind.Hero, Team = Team.Chaos, Position = new Position2(-1200, -5900), Health = 600, MaxHealth = 600, Level = 1 });
                return o;
            }
            Run(brain, At(139, 0.8, 1400));
            Run(brain, At(140, 0.25, left));
            return brain.Task;
        }
        TestAssert.True(Task(60, false) is not ("recall" or "retreat"), $"one hit from done, it stays ({Task(60, false)})");
        TestAssert.True(Task(1300, false) is "recall" or "retreat", $"a fight it loses, it leaves ({Task(1300, false)})");
        TestAssert.True(Task(60, true) is "recall" or "retreat" or "escape" or "flee", $"with an enemy near, it leaves ({Task(60, true)})");
    }

    [Check("brain.utility-312-jungle-first-spells")]
    public static void JunglersLearnWhatTheirPlayersDid()
    {
        int First(string champion)
        {
            var o = JungleOf(champion);
            o.Time = 5;
            o.Self.Unit.Level = 1;
            o.Self.SkillPoints = 1;
            foreach (var s in o.Self.Spells) { s.Rank = 0; s.Upgradeable = s.Slot != 3 || champion == "Udyr"; }
            return Run(new UtilityBrain(0, NoHand), o).First(a => a.Kind == BrainActionKind.Upgrade).Slot;
        }
        TestAssert.Equal(1, First("Sejuani"), "Sejuani W");
        TestAssert.Equal(1, First("Rammus"), "Rammus W");
        TestAssert.Equal(0, First("Nunu"), "Nunu Q");
        TestAssert.Equal(0, First("Udyr"), "Udyr Q, not his fourth stance");
    }

    [Check("brain.utility-312-jungle-consume-at-a-golem")]
    public static void NunuEatsTheGolemHeIsHitting()
    {
        var o = JungleOf("Nunu");
        var names = new[] { "Consume", "BloodBoil", "IceBlast", "AbsoluteZero" };
        for (var i = 0; i < 4; i++) { o.Self.Spells[i].Name = names[i]; o.Self.Spells[i].Ready = i == 0; }
        var q = o.Self.Spells[0];
        q.Targeting = 1; q.Range = 125;
        o.Self.Unit.AttackRange = 125;
        o.Self.Unit.Radius = 55;
        o.Self.Unit.Position = new Position2(-2000, -5760);
        o.Camps.Add(new CampView { Index = 1, Position = new Position2(-2000, -6000), Own = true });
        var golem = Camp(301, 1, -2000, -6000);
        golem.Radius = 100;
        golem.AttackTarget = o.Self.Unit.Id;
        o.Monsters.Add(golem);
        TestAssert.True(Run(new UtilityBrain(0, NoHand), o).Any(a => a is { Kind: BrainActionKind.Cast, Slot: 0, Target: 301 }),
            "Consume from where he hits it (240, its range and the golem's radius are 225)");
    }
}

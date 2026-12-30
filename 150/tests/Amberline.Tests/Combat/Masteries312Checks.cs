using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Data;
using Amberline.Network.Replication;
using Amberline.Scripting.BuildingBlocks;
using Amberline.Scripting.BuildingBlocks.Runtime;
using Amberline.Simulation;
using Amberline.Simulation.Combat;
using Amberline.Simulation.Spells.Bb;
using Amberline.Simulation.Stats;

namespace Amberline.Tests;

/// <summary>
/// The 3.12 masteries (scripts/Talents, ids 511-762) in a match, against the numbers measured on 3.12 replays or, where a script says so, the
/// client text alone. Pages are legal 3.12 pages (4 points of the tree a row, prerequisites at their maximum rank).
/// </summary>
public static partial class ChampionLiveRegressionChecks
{
    private static readonly Position2 MasteryMid = new(7000, 7000);

    private static MasteryPage Masteries312(Dictionary<int, int> ranks) => MasteryPage.Create(new MasteryCatalog(), ranks);

    private static void AdvanceSteps(Match match, double seconds)
    {
        for (var step = 0; step < (int)Math.Round(seconds * 30.0); step++) match.Runtime.Tick(1.0 / 30.0);
    }

    private static Entity OpenEnemyTurret(Match match) => match.Runtime.World.Entities.Values
        .Where(unit => unit.Alive && unit.Team == Team.Chaos && unit.UnitType == UnitType.Turret && !unit.Protected &&
                       !TurretRules.IsShrineTurret(unit))
        .OrderBy(unit => double.Hypot(unit.Position.X - MasteryMid.X, unit.Position.Z - MasteryMid.Z)).First();

    private static Entity Dummy(Match match, UnitType type, Team team, Position2 at) => match.Runtime.World.Register(
        new Entity(match.Runtime.World.Allocate(type), type == UnitType.Monster ? EntityKind.Neutral : EntityKind.Minion, type, team, at)
        { Health = 10000.0, MaxHealth = 10000.0, Armor = 0.0, SpellBlock = 0.0 });

    /// <summary>What one hit takes off a unit, given full health first unless <paramref name="fraction"/> says otherwise.</summary>
    private static double HitFor(Match match, Entity from, Entity to, double amount, DamageType type, DamageSourceKind kind,
        double fraction = 1.0, bool critical = false)
    {
        to.MaxHealth = 10000.0;
        to.Health = to.MaxHealth * fraction;
        var before = to.Health;
        TestAssert.True(match.Runtime.Combat.ApplyHit(from.NetId, to.NetId, amount, type, kind, typeByte: critical ? (byte)0x83 : (byte)0x84),
            "the hit lands");
        return before - to.Health;
    }

    /// <summary>
    /// The talents whose whole effect is a stat row: each one's own number reaches the hero (<c>HeroStatCalculator</c>), measured as the
    /// difference between a legal page with the talent and the same page without it, at champion level 18.
    /// </summary>
    [Check("masteries-312-stat-talents-reach-the-hero")]
    public static void StatTalents312()
    {
        var data = GameData.Default;
        var items = new ItemCatalog(data.Paths);
        HeroStats Stats(string champion, Dictionary<int, int> ranks) => HeroStatCalculator.Calculate(data, items,
            new HeroStatsInput(champion, 18, [null, null, null, null, null, null],
                masteries: ranks.Count == 0 ? MasteryPage.Empty : Masteries312(ranks)));
        // Fillers: four points in each earlier row, none of them a measured stat's.
        var o1 = new Dictionary<int, int> { [511] = 1, [514] = 2, [512] = 1 };
        var o2 = new Dictionary<int, int>(o1) { [522] = 3, [524] = 1 };
        var o3 = new Dictionary<int, int>(o2) { [531] = 3, [522] = 4 };
        var o4 = new Dictionary<int, int>(o3) { [541] = 2, [542] = 2 };
        var d1 = new Dictionary<int, int> { [611] = 1, [614] = 2, [612] = 1 };
        var d2 = new Dictionary<int, int>(d1) { [621] = 3, [622] = 1 };
        var d3 = new Dictionary<int, int>(d2) { [631] = 2, [632] = 2 };
        var d4 = new Dictionary<int, int>(d3) { [641] = 1, [642] = 3 };
        var u1 = new Dictionary<int, int> { [711] = 1, [712] = 3 };
        var u2 = new Dictionary<int, int>(u1) { [721] = 1, [722] = 3 };
        var u3 = new Dictionary<int, int>(u2) { [732] = 1, [734] = 1, [731] = 2 };
        var u4 = new Dictionary<int, int>(u3) { [742] = 4 };
        var u5 = new Dictionary<int, int>(u4) { [751] = 1, [752] = 3 };
        var annie = Stats("Annie", []);
        var cases = new (string Name, Dictionary<int, int> Base, int Id, int Rank, string Champion, Func<HeroStats, double> Read, double Expected)[]
        {
            ("513 Sorcery", new() { [511] = 1 }, 513, 4, "Annie", s => s.CooldownMod, -0.04),
            ("522 Deadliness", o1, 522, 4, "Annie", s => s.AttackDamage, 12.0),
            ("522 Deadliness, one point", o1, 522, 1, "Annie", s => s.AttackDamage, 3.0),
            ("523 Blast", o1, 523, 4, "Annie", s => s.AbilityPower, 18.0),
            ("532 Weapon Expertise", new(o1) { [522] = 4 }, 532, 1, "Annie", s => s.ArmorPenPercent, 0.08),
            ("533 Arcane Knowledge", new(o1) { [523] = 4 }, 533, 1, "Annie", s => s.MagicPenPercent, 0.08),
            ("542 Brute Force", o3, 542, 2, "Annie", s => s.AttackDamage, 3.0),
            ("543 Mental Force", o3, 543, 3, "Annie", s => s.AbilityPower, 6.0),
            ("552 Sunder", o4, 552, 3, "Annie", s => s.ArmorPenFlat, 5.0),
            ("552 Sunder, two points", o4, 552, 2, "Annie", s => s.ArmorPenFlat, 3.5),
            ("613 Durability", new() { [611] = 1 }, 613, 4, "Annie", s => s.MaxHp, 108.0),
            ("621 Hardiness", d1, 621, 3, "Annie", s => s.Armor, 5.0),
            ("622 Resistance", d1, 622, 3, "Annie", s => s.SpellBlock, 5.0),
            ("633 Veteran's Scars", new() { [613] = 4, [621] = 3, [622] = 1 }, 633, 1, "Annie", s => s.MaxHp, 30.0),
            ("643 Juggernaut", d3, 643, 3, "Annie", s => s.MaxHp, annie.MaxHp * 0.04),
            // 652: 5 % of the bonus part, here the 5 and 2 of the page's own Hardiness and Resistance.
            ("652 Legendary Armor (armor)", d4, 652, 3, "Annie", s => s.Armor, 5.0 * 0.05),
            ("652 Legendary Armor (magic resist)", d4, 652, 3, "Annie", s => s.SpellBlock, 2.0 * 0.05),
            ("653 Good Hands", d4, 653, 1, "Annie", s => s.TimeDeadPercent, 0.10),
            ("713 Meditation", new() { [711] = 1 }, 713, 3, "Annie", s => s.MpRegen, 0.6),
            ("723 Expanded Mind", u1, 723, 3, "Annie", s => s.MaxMp, 180.0),
            ("723 Expanded Mind gives no energy", u1, 723, 3, "LeeSin", s => s.EnergyPool, 0.0),
            ("731 Greed", u2, 731, 4, "Annie", s => s.GoldPer10Mod, 2.0),
            ("733 Vampirism (life steal)", u2, 733, 3, "Annie", s => s.LifeSteal, 0.03),
            ("733 Vampirism (spell vamp)", u2, 733, 3, "Annie", s => s.SpellVamp, 0.03),
            ("742 Awareness", u3, 742, 4, "Annie", s => s.ExperiencePercent, 0.05),
            ("743 Strength of Spirit", u3, 743, 3, "Annie", s => s.HpRegen, annie.MaxMp * 0.0075 / 5.0),
            ("752 Intelligence", u4, 752, 3, "Annie", s => s.CooldownMod, -0.06),
            ("762 Nimble", u5, 762, 1, "Annie", s => s.MoveSpeed, annie.MoveSpeed * 0.03),
        };
        var failures = new List<string>();
        foreach (var (name, basis, id, rank, champion, read, expected) in cases)
        {
            try
            {
                var delta = read(Stats(champion, new Dictionary<int, int>(basis) { [id] = rank })) - read(Stats(champion, basis));
                if (Math.Abs(delta - expected) > 1e-6) failures.Add($"{name}: {delta:F6}, want {expected:F6}");
            }
            catch (Exception ex) { failures.Add($"{name}: page refused ({ex.Message})"); }
        }
        // 512 Fury: the attack-speed composition is the calculator's own; the share itself is additive (0.04 of the base speed).
        var fury = Stats("Annie", new() { [512] = 4 }).AttackSpeedMod - annie.AttackSpeedMod;
        if (Math.Abs(fury - 0.04) > 1e-6) failures.Add($"512 Fury: {fury:F6}, want 0.04");
        var tenacity = Stats("Annie", d4).Hardness;
        if (Math.Abs(tenacity - 0.15) > 1e-6) failures.Add($"642 Tenacious: {tenacity:F6}, want 0.15");
        TestAssert.True(failures.Count == 0, "stat talents: " + string.Join("; ", failures));
    }

    /// <summary>
    /// The attacker's talents on a real hit: Destruction x1.05 on a turret, Havoc x1.02, Executioner x1.05 below half health but never on a turret,
    /// Butcher +4 before the multipliers on minions and monsters. True damage is left alone.
    /// </summary>
    [Check("masteries-312-live-damage-dealt")]
    public static void DamageDealt312()
    {
        var failures = new List<string>();
        void Want(string name, double got, double want)
        {
            if (Math.Abs(got - want) > 1e-6) failures.Add($"{name}: {got:F4}, want {want:F4}");
        }
        using var match = new Match("Annie", Team.Order, masteries: Masteries312(new()
            { [511] = 1, [514] = 2, [513] = 1, [522] = 4, [524] = 1, [531] = 3, [542] = 2, [541] = 2, [551] = 1, [552] = 3, [562] = 1 }));
        var hero = match.Hero(0); var enemy = match.Hero(1);
        hero.Position = MasteryMid; enemy.Position = MasteryMid + new Position2(300, 0);
        var minion = Dummy(match, UnitType.Minion, Team.Chaos, hero.Position);
        var monster = Dummy(match, UnitType.Monster, Team.Neutral, hero.Position);
        foreach (var (unit, name) in new[] { (minion, "minion"), (monster, "monster") })
        {
            Want($"514 and 531 on a {name}", HitFor(match, hero, unit, 100.0, DamageType.Magic, DamageSourceKind.Basic), 104.0 * 1.02);
            Want($"531 with a spell on a {name}", HitFor(match, hero, unit, 100.0, DamageType.Magic, DamageSourceKind.Spell), 102.0);
            Want($"562 on a {name} at 49 %", HitFor(match, hero, unit, 100.0, DamageType.Magic, DamageSourceKind.Spell, 0.49), 102.0 * 1.05);
            Want($"562 on a {name} at 51 %", HitFor(match, hero, unit, 100.0, DamageType.Magic, DamageSourceKind.Spell, 0.51), 102.0);
            Want($"true damage on a {name}", HitFor(match, hero, unit, 100.0, DamageType.True, DamageSourceKind.Spell, 0.49), 100.0);
        }
        enemy.SpellBlock = 0.0;
        Want("531 and 562 on a champion", HitFor(match, hero, enemy, 100.0, DamageType.Magic, DamageSourceKind.Spell, 0.49) /
            HitFor(match, hero, enemy, 100.0, DamageType.True, DamageSourceKind.Spell),
            1.02 * 1.05 * CombatRules.ResistanceMultiplier(enemy.SpellBlock));
        var turret = OpenEnemyTurret(match);
        var plain = HitFor(match, hero, turret, 100.0, DamageType.True, DamageSourceKind.Spell);
        Want("true damage on a turret", plain, 100.0);
        Want("524 and 531 on a turret, 562 silent",
            HitFor(match, hero, turret, 100.0, DamageType.Magic, DamageSourceKind.Spell, 0.49),
            102.0 * 1.05 * CombatRules.ResistanceMultiplier(turret.SpellBlock));
        TestAssert.True(failures.Count == 0, "damage dealt: " + string.Join("; ", failures));
    }

    /// <summary>
    /// The target's talents, in the order measured on 3.12 replays: ((raw - 3 [641]) x armor - 2 [631 or 614]) x 0.97 [662], a critical strike
    /// x 0.9 [654] before the flat reductions, a turret's hit x 0.95 [634].
    /// </summary>
    [Check("masteries-312-live-damage-taken")]
    public static void DamageTaken312()
    {
        var failures = new List<string>();
        void Want(string name, double got, double want)
        {
            if (Math.Abs(got - want) > 1e-6) failures.Add($"{name}: {got:F4}, want {want:F4}");
        }
        using var match = new Match("Annie", Team.Order, masteries: Masteries312(new()
            { [613] = 4, [614] = 2, [621] = 1, [624] = 1, [631] = 2, [633] = 1, [634] = 1, [641] = 1, [643] = 3, [651] = 1, [652] = 2, [654] = 1, [662] = 1 }));
        var hero = match.Hero(0); var enemy = match.Hero(1);
        hero.Position = MasteryMid; enemy.Position = MasteryMid + new Position2(3000, 0);
        AdvanceSteps(match, 1.5);
        var armor = CombatRules.ResistanceMultiplier(hero.Armor);
        var resist = CombatRules.ResistanceMultiplier(hero.SpellBlock);
        var minion = Dummy(match, UnitType.Minion, Team.Chaos, hero.Position);
        var monster = Dummy(match, UnitType.Monster, Team.Neutral, hero.Position);
        Want("641, 631 and 662, a champion's attack", HitFor(match, enemy, hero, 100.0, DamageType.Physical, DamageSourceKind.Basic), ((100.0 - 3.0) * armor - 2.0) * 0.97);
        Want("631 and 662, a champion's spell", HitFor(match, enemy, hero, 100.0, DamageType.Magic, DamageSourceKind.Spell), (100.0 * resist - 2.0) * 0.97);
        Want("a champion's true damage", HitFor(match, enemy, hero, 100.0, DamageType.True, DamageSourceKind.Spell), 100.0);
        Want("614 and 662, a monster's attack", HitFor(match, monster, hero, 100.0, DamageType.Physical, DamageSourceKind.Basic), (100.0 * armor - 2.0) * 0.97);
        Want("654, a monster's critical strike", HitFor(match, monster, hero, 100.0, DamageType.Physical, DamageSourceKind.Basic, critical: true), (90.0 * armor - 2.0) * 0.97);
        Want("662 alone, a lane minion's attack", HitFor(match, minion, hero, 100.0, DamageType.Physical, DamageSourceKind.Basic), 100.0 * armor * 0.97);
        // A turret has rules of its own (armor penetration, its buffs): the same hit on the same champion without the two talents is the reference.
        double FromTurret(int safeguard)
        {
            using var other = new Match("Annie", Team.Order, masteries: Masteries312(new Dictionary<int, int>
                { [613] = 4, [614] = 2, [621] = 1, [624] = 1, [631] = 1, [633] = 1, [632] = 1, [634] = safeguard }
                .Where(pair => pair.Value > 0).ToDictionary(pair => pair.Key, pair => pair.Value)));
            other.Hero(0).Position = MasteryMid;
            AdvanceSteps(other, 0.5);
            return HitFor(other, OpenEnemyTurret(other), other.Hero(0), 100.0, DamageType.Physical, DamageSourceKind.Basic);
        }
        Want("634, a turret's attack", FromTurret(1) / FromTurret(0), 0.95);
        // 624 Bladed Armor: 6 true damage back to a minion or a monster, none to a champion.
        foreach (var (unit, name, want) in new[] { (minion, "minion", 6.0), (monster, "monster", 6.0), (enemy, "champion", 0.0) })
        {
            var before = unit.Health;
            HitFor(match, unit, hero, 10.0, DamageType.Physical, DamageSourceKind.Basic);
            Want($"624 on a {name}", before - unit.Health, want);
        }
        TestAssert.True(failures.Count == 0, "damage taken: " + string.Join("; ", failures));
    }

    /// <summary>
    /// The on-hit talents: Spellsword's 5 % of the ability power as its own magic damage on a champion, a minion and a monster, never on a
    /// turret; Frenzy after a critical strike; Pickpocket's gold on a champion, 3 ranged and 5 melee, once in 5 seconds.
    /// </summary>
    [Check("masteries-312-live-on-hit-talents")]
    public static void OnHitTalents312()
    {
        var failures = new List<string>();
        {
            using var match = new Match("Annie", Team.Order, masteries: Masteries312(new()
                { [513] = 4, [523] = 4, [533] = 1, [531] = 3, [541] = 2, [542] = 1, [544] = 1, [551] = 1 }));
            var hero = match.Hero(0); var enemy = match.Hero(1);
            hero.Position = MasteryMid; enemy.Position = MasteryMid + new Position2(300, 0);
            hero.Buffs.Add(new BuffState("ability-power", new BuffPayload { AbilityPower = 200.0 }, expiresAt: 100.0));
            match.Runtime.HeroStats.Refresh(hero);
            AdvanceSteps(match, 0.5);
            var power = hero.AbilityPower * 0.05;
            foreach (var (unit, name) in new[]
                     {
                         (Dummy(match, UnitType.Minion, Team.Chaos, hero.Position), "minion"),
                         (Dummy(match, UnitType.Monster, Team.Neutral, hero.Position), "monster"),
                     })
            {
                var got = HitFor(match, hero, unit, 100.0, DamageType.True, DamageSourceKind.Basic);
                var want = 100.0 + power * 1.02 * CombatRules.ResistanceMultiplier(unit.SpellBlock);
                if (Math.Abs(got - want) > 1e-6) failures.Add($"544 Spellsword on a {name}: {got:F4}, want {want:F4}");
            }
            // A turret takes a share of the ability power from every champion's attack: only that share, with and without the talent.
            double OnTurret(int spellsword)
            {
                using var other = new Match("Annie", Team.Order, masteries: Masteries312(new Dictionary<int, int>
                    { [513] = 4, [523] = 4, [531] = 3, [533] = 1, [541] = 2, [544] = spellsword }
                    .Where(pair => pair.Value > 0).ToDictionary(pair => pair.Key, pair => pair.Value)));
                other.Hero(0).Buffs.Add(new BuffState("ability-power", new BuffPayload { AbilityPower = 200.0 }, expiresAt: 100.0));
                other.Runtime.HeroStats.Refresh(other.Hero(0));
                AdvanceSteps(other, 0.5);
                return HitFor(other, other.Hero(0), OpenEnemyTurret(other), 100.0, DamageType.Physical, DamageSourceKind.Basic);
            }
            if (Math.Abs(OnTurret(1) - OnTurret(0)) > 1e-6) failures.Add($"544 Spellsword on a turret: {OnTurret(0):F4} becomes {OnTurret(1):F4}");
            if (hero.Buffs.Any(buff => buff.Name == "MasterAttackSpeedBuff")) failures.Add("551 Frenzy without a critical strike");
            var speed = hero.AttackSpeedMod;
            HitFor(match, hero, enemy, 100.0, DamageType.Physical, DamageSourceKind.Basic, critical: true);
            AdvanceSteps(match, 0.5);
            if (Math.Abs(hero.AttackSpeedMod - speed - 0.10) > 1e-6) failures.Add($"551 Frenzy: {hero.AttackSpeedMod - speed:F4}, want 0.10");
            AdvanceSteps(match, 2.0);
            if (hero.Buffs.Any(buff => buff.Name == "MasterAttackSpeedBuff")) failures.Add("551 Frenzy still on 2.5 s after the strike");
        }
        foreach (var (champion, gold) in new[] { ("Annie", 3.0), ("Garen", 5.0) })
        {
            using var match = new Match(champion, Team.Order, masteries: Masteries312(new()
                { [711] = 1, [713] = 3, [722] = 3, [721] = 1, [731] = 4, [742] = 4, [751] = 1 }));
            var hero = match.Hero(0); var enemy = match.Hero(1);
            hero.Position = MasteryMid; enemy.Position = MasteryMid + new Position2(100, 0);
            AdvanceSteps(match, 0.5);
            double Gain(Entity unit)
            {
                var before = hero.Gold;
                HitFor(match, hero, unit, 10.0, DamageType.Physical, DamageSourceKind.Basic);
                return hero.Gold - before;
            }
            var minion = Gain(Dummy(match, UnitType.Minion, Team.Chaos, hero.Position));
            var first = Gain(enemy); var second = Gain(enemy);
            AdvanceSteps(match, 5.2);
            var third = Gain(enemy);
            if (minion != 0.0 || Math.Abs(first - gold) > 1e-6 || second != 0.0 || Math.Abs(third - gold) > 1e-6)
                failures.Add($"751 Pickpocket on {champion}: minion {minion}, champion {first} / {second} / after 5 s {third}, want 0, {gold}, 0, {gold}");
        }
        TestAssert.True(failures.Count == 0, "on-hit talents: " + string.Join("; ", failures));
    }

    /// <summary>
    /// The talents that follow the champion's state: Perseverance (missing health), Defender (enemy champions in sight), Wanderer (out of combat),
    /// Lethality (twice on a melee champion), Tenacious and Relentless on an enemy's slow and stun.
    /// </summary>
    [Check("masteries-312-live-state-talents")]
    public static void StateTalents312()
    {
        var failures = new List<string>();
        void Want(string name, double got, double want, double tolerance = 1e-6)
        {
            if (Math.Abs(got - want) > tolerance) failures.Add($"{name}: {got:F5}, want {want:F5}");
        }
        {
            using var match = new Match("Annie", Team.Order, enemyChampion: "Ashe", masteries: Masteries312(new()
                { [612] = 3, [614] = 1, [622] = 3, [621] = 1, [632] = 2, [631] = 2, [642] = 3, [641] = 1, [651] = 1 }));
            var hero = match.Hero(0); var enemy = match.Hero(1);
            hero.Position = MasteryMid; enemy.Position = new Position2(3000, 11500);
            match.Runtime.HeroStats.Refresh(hero);
            hero.Health = hero.MaxHealth;
            AdvanceSteps(match, 1.5);
            var regen = hero.HealthRegen; var armor = hero.Armor; var resist = hero.SpellBlock;
            hero.Health = hero.MaxHealth * 0.5;
            AdvanceSteps(match, 0.3);
            var share = 1.0 - hero.Health / hero.MaxHealth;
            Want("612 Perseverance at half health", hero.HealthRegen - regen, 6.0 / 5.0 * 0.5, 0.01);
            if (share < 0.45) failures.Add($"612: the health went back up ({share:F2} missing)");
            enemy.Position = MasteryMid + new Position2(400, 0);
            AdvanceSteps(match, 1.5);
            Want("651 Defender, armor", hero.Armor - armor, 1.0);
            Want("651 Defender, magic resist", hero.SpellBlock - resist, 1.0);
            enemy.Position = MasteryMid + new Position2(900, 0);
            AdvanceSteps(match, 1.5);
            Want("651 Defender beyond 700", hero.Armor - armor, 0.0);

            var ashe = match.Runtime.Dependencies.ChampionDispatcher.FindModule("Ashe") as BbChampionModule;
            var stun = ashe?.Buffs?.Add(new BbBuffRequest(hero, enemy, "Stun", (int)BbBuffAddType.BUFF_REPLACE_EXISTING,
                (int)BbBuffType.BUFF_Stun, 1, 2.5, 0.0, true, new BbTable()));
            if (stun is null) failures.Add("642: the enemy's stun was not placed");
            else Want("642 Tenacious on a 2.5 s stun", stun.ExpiresAt, 2.125);
            var speed = hero.Speed;
            hero.Buffs.Add(new BuffState("exhaust-slow", new BuffPayload { MoveSpeedMult = -0.3 }, expiresAt: 100.0));
            match.Runtime.HeroStats.SettleStats(hero);
            Want("632 Relentless on a 30 % slow", hero.Speed / speed, 0.745);
        }
        {
            using var match = new Match("Annie", Team.Order, masteries: Masteries312(new() { [712] = 3 }));
            var hero = match.Hero(0); var enemy = match.Hero(1);
            hero.Position = MasteryMid; enemy.Position = new Position2(3000, 11500);
            AdvanceSteps(match, 0.5);
            var fast = hero.Speed;
            HitFor(match, enemy, hero, 10.0, DamageType.Physical, DamageSourceKind.Basic);
            AdvanceSteps(match, 0.5);
            var slow = hero.Speed;
            Want("712 Wanderer", fast / slow, 1.02);
            AdvanceSteps(match, 4.0);
            Want("712 Wanderer 4.5 s after the hit", hero.Speed, slow);
            AdvanceSteps(match, 1.0);
            Want("712 Wanderer 5.5 s after the hit", hero.Speed, fast);
        }
        foreach (var (champion, want) in new[] { ("Annie", 0.05), ("Garen", 0.10) })
        {
            double Crit(int rank)
            {
                using var match = new Match(champion, Team.Order, masteries: Masteries312(rank == 0
                    ? new() { [513] = 4, [523] = 4, [531] = 3, [533] = 1 }
                    : new() { [513] = 4, [523] = 4, [531] = 3, [533] = 1, [541] = rank }));
                AdvanceSteps(match, 0.5);
                return match.Runtime.HeroStats.Calculate(match.Hero(0)).CritMultiplier;
            }
            Want($"541 Lethality on {champion}", Crit(2) - Crit(0), want);
        }
        TestAssert.True(failures.Count == 0, "state talents: " + string.Join("; ", failures));
    }

    /// <summary>
    /// Havoc is in the hits of Crescent Slash and Cull the Meek, though their scripts pass IgnoreDamageIncreaseMods (replays of 3.11 to 3.13).
    /// </summary>
    [Check("masteries-312-havoc-reaches-the-spells-that-ignore-increases")]
    public static void HavocIgnored312()
    {
        double Hit(string champion, int slot, int havoc)
        {
            using var match = new Match(champion, Team.Order, enemyChampion: "Garen", masteries: Masteries312(new Dictionary<int, int>
                { [513] = 4, [523] = 4, [531] = havoc, [533] = 1 }.Where(pair => pair.Value > 0).ToDictionary(pair => pair.Key, pair => pair.Value)));
            var hero = match.Hero(0); var enemy = match.Hero(1);
            hero.Position = MasteryMid; enemy.Position = MasteryMid + new Position2(200, 0);
            AdvanceSteps(match, 1.0);
            enemy.Health = enemy.MaxHealth;
            var before = enemy.Health;
            TestAssert.True(match.TryCastGround(0, slot, enemy.Position), $"{champion}: the spell");
            for (var step = 0; step < 30 && enemy.Health >= before; step++) match.Runtime.Tick(1.0 / 30.0);
            TestAssert.True(enemy.Health < before, $"{champion}, slot {slot}: the hit");
            return before - enemy.Health;
        }
        foreach (var (champion, slot, want) in new[] { ("Akali", 2, 1.02), ("Renekton", 0, 1.02) })
        {
            var (with, without) = (Hit(champion, slot, 3), Hit(champion, slot, 0));
            TestAssert.Near(want, with / without, 1e-3, $"{champion}, slot {slot}: {with:F2} with Havoc, {without:F2} without");
        }
    }

    /// <summary>
    /// Wealth's 50 gold comes once; Biscuiteer and Explorer put the biscuit and the ward in the inventory (measured on Summoner's Rift); Scout
    /// widens a ward's sight by 330 for its first 5 seconds; Artificer shortens the cooldown an item's script sets.
    /// </summary>
    [Check("masteries-312-live-start-and-items")]
    public static void StartAndItems312()
    {
        var failures = new List<string>();
        {
            using var match = new Match("Annie", Team.Order, ally: true, allyChampion: "Annie", masteries: Masteries312(new()
                { [711] = 1, [713] = 3, [722] = 3, [721] = 1, [731] = 4, [734] = 1, [741] = 2, [744] = 1 }));
            var hero = match.Hero(0); var ally = match.Hero(2); var enemy = match.Hero(1);
            enemy.Position = new Position2(3000, 11500);
            AdvanceSteps(match, 1.0);
            if (Math.Abs(hero.Gold - ally.Gold - 50.0) > 1e-6) failures.Add($"741 Wealth: {hero.Gold - ally.Gold:F2} gold more, 50 wanted");
            var held = hero.Inventory.Select(slot => slot?.ItemId ?? 0).ToArray();
            if (held.Contains(2052)) failures.Add("734: a Poro-Snax on Summoner's Rift");
            if (!held.Contains(2009) || !held.Contains(2050)) failures.Add($"734 and 744: the inventory holds {string.Join(",", held)}");
            hero.Level = 2;
            match.Runtime.HeroStats.Refresh(hero);
            match.Runtime.Spells.LoadoutHooks?.OwnerFor(hero);
            AdvanceSteps(match, 1.0);
            match.Runtime.Combat.ApplyHit(enemy.NetId, hero.NetId, 1.0e6, DamageType.True, DamageSourceKind.Spell);
            AdvanceSteps(match, 20.0);
            if (!hero.Alive) failures.Add("the hero did not respawn in 20 s");
            if (Math.Abs(hero.Gold - ally.Gold - 50.0) > 1e-6) failures.Add($"741 Wealth after a level-up and a death: {hero.Gold - ally.Gold:F2}, 50 wanted");
        }
        {
            using var match = new Match("Morgana", Team.Order, masteries: Masteries312(new() { [711] = 1, [712] = 3, [721] = 1, [724] = 2 }));
            var hero = match.Hero(0);
            hero.Inventory = [new InventorySlot(2044), null, null, null, null, null];
            AdvanceSteps(match, 0.5);
            TestAssert.True(match.TryCastGround(0, 4, new Position2(7100, 7000)), "the sight ward is placed");
            AdvanceSteps(match, 0.5);
            var ward = match.Runtime.World.Entities.Values.Single(unit => unit.IsWard);
            var wide = VisibilityRules.BubbleRadiusMods(ward).Flat;
            AdvanceSteps(match, 5.0);
            var after = VisibilityRules.BubbleRadiusMods(ward).Flat;
            if (Math.Abs(wide - after - 330.0) > 1e-6) failures.Add($"721 Scout: {wide:F1} then {after:F1}, 330 more in the first 5 s wanted");
        }
        TestAssert.True(failures.Count == 0, "start and items: " + string.Join("; ", failures));
    }

    /// <summary>
    /// What two masteries do while a summoner spell is chosen: Summoner's Resolve with Heal (+5 health per level) and Summoner's Wrath with Ignite
    /// (+5 attack damage and ability power on cooldown only).
    /// </summary>
    [Check("masteries-312-live-summoner-passives")]
    public static void SummonerPassives312()
    {
        var failures = new List<string>();
        double Health(Dictionary<int, int> page, string spell)
        {
            using var match = new Match("Annie", Team.Order, masteries: Masteries312(page));
            var hero = match.Hero(0);
            hero.SummonerSpells = [spell, "SummonerFlash"];
            hero.Level = 7;
            AdvanceSteps(match, 0.5);
            return match.Runtime.HeroStats.Calculate(hero).MaxHp;
        }
        var bare = Health(new() { [711] = 1 }, "SummonerHeal");
        var heal = Health(new() { [611] = 1 }, "SummonerHeal");
        var none = Health(new() { [611] = 1 }, "SummonerDot");
        if (Math.Abs(heal - bare - 35.0) > 1e-6 || Math.Abs(none - bare) > 1e-6)
            failures.Add($"611 with Heal at level 7: {heal - bare:F3} (35 wanted), without {none - bare:F3} (0 wanted)");
        using (var match = new Match("Annie", Team.Order, masteries: Masteries312(new() { [511] = 1 })))
        {
            var hero = match.Hero(0); var enemy = match.Hero(1);
            enemy.Position = new Position2(3000, 11500);
            hero.SummonerSpells = ["SummonerDot", "SummonerFlash"];
            (double Ad, double Ap) Read()
            {
                AdvanceSteps(match, 0.5);
                return (hero.AttackDamage, hero.AbilityPower);
            }
            var ready = Read();
            hero.SummonerCooldowns[0] = 60.0;
            var cooling = Read();
            hero.SummonerCooldowns[0] = 0.0;
            var again = Read();
            if (Math.Abs(cooling.Ad - ready.Ad - 5.0) > 1e-6 || Math.Abs(cooling.Ap - ready.Ap - 5.0) > 1e-6 || again != ready)
                failures.Add($"511 with Ignite: ready {ready}, on cooldown {cooling}, ready again {again} (+5 and +5 wanted)");
        }
        TestAssert.True(failures.Count == 0, "summoner passives: " + string.Join("; ", failures));
    }
}

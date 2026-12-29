using Amberline.Core;
using Amberline.Simulation;
using Amberline.Scripting.BuildingBlocks.Runtime;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>What the replays of 3.11 and 3.12 showed when every champion was played beside them once more.</summary>
public static class Sweep312Checks
{
    private static Match Arena(string champion, string foe = "Garen", double gap = 300, int skin = 0, int rank = 1)
    {
        var match = new Match(champion, foeChampion: foe);
        match.Hero.SkinId = skin;
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7000 + gap, 7000);
        match.Foe.MaxHealth = match.Foe.Health = 100000;
        for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = slot == 3 ? Math.Min(rank, 3) : rank;
        match.Refill();
        match.Advance(0.3);
        return match;
    }

    private static List<uint> Made(Match match, string effect) =>
        match.Log.EffectCalls.Where(call => string.Equals(call.Name, effect, StringComparison.OrdinalIgnoreCase)).Select(call => call.Id).ToList();

    private static bool Holds(Entity unit, string name) => unit.Buffs.Any(buff => string.Equals(buff.Name, name, StringComparison.OrdinalIgnoreCase));

    private static string? Replaced(Entity unit, string clip) => unit.ScriptAnimationOverrides
        .Where(entry => entry.Key.Equals(clip, StringComparison.OrdinalIgnoreCase)).Select(entry => entry.Value).FirstOrDefault();

    // His end after the split is credited to the killer and is no damage: the scoreboard read 99 999 more.
    [Check("scripting.sweep-312-the-end-of-a-split-zac-is-no-damage")]
    public static void ZacEnds()
    {
        using var match = Arena("Zac");
        for (var slot = 0; slot < 4; slot++) match.Module.OnRankUp(match.Runtime.Spells, match.Hero, slot, 1);
        match.Advance(0.5);
        match.Hero.Health = 50;
        match.Runtime.SpellCombat.ApplyDamage(match.Foe, match.Hero, 200, DamageType.True, DamageSourceKind.Spell);
        match.Advance(1.5);
        TestAssert.True(match.Hero.Alive, "he splits");
        var blobs = match.Runtime.World.Entities.Values.Where(unit => unit.Alive && Holds(unit, "ZacRebirthBlob")).ToList();
        TestAssert.Equal(4, blobs.Count, "four pieces");
        var before = match.Foe.MatchStatistics.TotalDamageDealtToChampions;
        var taken = match.Hero.MatchStatistics.TotalDamageTaken;
        foreach (var blob in blobs) match.Runtime.SpellCombat.ApplyDamage(match.Foe, blob, 100000, DamageType.True, DamageSourceKind.Spell);
        match.Advance(10);
        TestAssert.False(match.Hero.Alive, "he dies with his last piece");
        TestAssert.Equal(1, match.Foe.ChampionKills, "the kill is the foe's");
        TestAssert.Near(before, match.Foe.MatchStatistics.TotalDamageDealtToChampions, 1.0, "no damage dealt");
        TestAssert.True(match.Hero.MatchStatistics.TotalDamageTaken - taken <= match.Hero.MaxHealth, "no more taken than he had");
    }

    // 38 gusts of 38 fly 1100, the first entry of the range table; 1175 follows.
    [Check("scripting.sweep-312-righteous-gust-flies-1100-at-every-rank")]
    public static void Gust()
    {
        foreach (var (rank, gap, hit) in new[] { (1, 1000.0, true), (5, 1000.0, true), (5, 1190.0, false) })
        {
            using var match = Arena("Galio", gap: gap, rank: rank);
            match.Foe.Position = new Position2(7000 + gap, 7000);
            var before = match.Foe.Health;
            TestAssert.True(match.Cast(2, at: new Position2(7800, 7000)), "Righteous Gust casts");
            match.Advance(1.6);
            TestAssert.Equal(hit, match.Foe.Health < before - 20, $"rank {rank}, a unit {gap} away");
        }
    }

    // Two chompers under one champion (3.12): the 1.5 s start again, its three parts, one more when the time allows it, never six.
    [Check("scripting.sweep-312-two-chompers-burn-one-champion-once")]
    public static void Chompers()
    {
        double Burn(int fires)
        {
            using var match = Arena("Jinx");
            var before = match.Foe.Health;
            for (var fire = 0; fire < fires; fire++)
            {
                var vars = new Amberline.Scripting.BuildingBlocks.Runtime.BbTable();
                vars["Level"] = 1.0;
                match.Runtime.Spells.UnitScripts!.Buffs!.Add(new Amberline.Simulation.Spells.Bb.BbBuffRequest(match.Foe, match.Hero, "JinxEFireBurn",
                    (int)BbBuffAddType.BUFF_RENEW_EXISTING, (int)Amberline.Core.Buffs.BuffType.Stun, 1, 1.5, 0.03, false, vars));
                match.Advance(0.1);
            }
            match.Advance(3);
            return before - match.Foe.Health;
        }
        var one = Burn(1);
        TestAssert.True(one > 10, $"one chomper burns: {one:0.0}");
        var two = Burn(2);
        TestAssert.True(two > one * 0.95 && two < one * 1.4, $"two burn four parts at most: {one:0.0}, {two:0.0}");
    }

    // An attack stops the count of Focus for three seconds and spends the certain critical strike (3.12: 147 of 147).
    [Check("scripting.sweep-312-focus-stops-at-an-attack-and-is-spent-by-it")]
    public static void Focus()
    {
        using var match = Arena("Ashe", gap: 400);
        match.Advance(40);
        TestAssert.True(Holds(match.Hero, "AsheCritChanceReady"), "100 Focus after a long rest");
        match.Hero.AttackTarget = match.Foe.NetId;
        match.Advance(1.5);
        TestAssert.False(Holds(match.Hero, "AsheCritChanceReady"), "the attack spends it");
        match.Advance(8);
        TestAssert.False(Holds(match.Hero, "AsheCritChance"), "no Focus while she attacks");
        match.Hero.AttackTarget = null;
        match.Advance(6);
        TestAssert.True(Holds(match.Hero, "AsheCritChance"), "it counts again after a pause");
    }

    // Riot's 3.11 server lets Chomp and Three Talon Strike land on turrets (3 and 17 blows), without what they do to a unit.
    [Check("scripting.sweep-312-chomp-and-three-talon-strike-land-on-turrets")]
    public static void Structures()
    {
        foreach (var (champion, buff, blow) in new[] { ("Trundle", "TrundleTrollSmash", "TrundleQDebuff"), ("XinZhao", "XenZhaoComboTarget", "XenZhaoKnockup") })
        {
            using var match = Arena(champion, gap: 2000);
            var turret = Turret(match, 7150);
            TestAssert.True(match.Cast(0), "the spell readies the blow");
            match.Advance(0.2);
            match.Hero.AttackTarget = turret.NetId;
            match.Advance(4);
            TestAssert.False(Holds(match.Hero, buff), $"{champion}: the blow is spent on the turret");
            TestAssert.False(Holds(turret, blow), $"{champion}: nothing stays on the turret");
        }
    }

    // Valor marks no turret (3.11 to 3.13: 0 of 346 marks).
    [Check("scripting.sweep-312-valor-marks-no-turret")]
    public static void Harrier()
    {
        using var match = Arena("Quinn", gap: 4000);
        var turret = Turret(match, 7400);
        match.Hero.AttackTarget = turret.NetId;
        for (var second = 0; second < 12; second++)
        {
            match.Advance(1);
            TestAssert.False(Holds(turret, "QuinnW"), "the turret is not marked");
        }
        TestAssert.True(turret.Health < turret.MaxHealth, "the turret is hit");
    }

    private static Entity Turret(Match match, double x)
    {
        var turret = new Entity(match.Runtime.World.Allocate(UnitType.Turret), EntityKind.Turret, UnitType.Turret, Team.Chaos, new Position2(x, 7000))
            { Name = "Tower", Health = 50000, MaxHealth = 50000, Created = true, Visible = true };
        match.Runtime.World.Register(turret);
        return turret;
    }

    // Frost Armor comes from units, not from structures (3.11 to 3.13: 1 of 45 attacks).
    [Check("scripting.sweep-312-frost-armor-is-not-given-by-a-turret")]
    public static void FrostArmor()
    {
        using var match = Arena("Sejuani", gap: 120);
        var turret = Turret(match, 6850);
        match.Hero.AttackTarget = turret.NetId;
        match.Advance(3);
        TestAssert.True(turret.Health < turret.MaxHealth, "the turret is hit");
        TestAssert.False(Holds(match.Hero, "SejuaniPassiveStacks"), "no Frost Armor");
        match.Hero.AttackTarget = match.Foe.NetId;
        match.Advance(2);
        TestAssert.True(Holds(match.Hero, "SejuaniPassiveStacks"), "Frost Armor from a champion");
    }

    // The booster of the rocket goes when a rocket hits (3.12 and 3.13: 27 of 27).
    [Check("scripting.sweep-312-the-booster-goes-with-the-rocket")]
    public static void Booster()
    {
        using var match = Arena("Jinx", gap: 2600);
        TestAssert.True(match.Cast(3, at: new Position2(9600, 7000)), "the rocket leaves");
        match.Advance(1.5);
        var made = Made(match, "Jinx_R_Booster.troy");
        TestAssert.Equal(1, made.Count, "one booster");
        TestAssert.False(match.Log.Killed.Contains(made[0]), "it stays in flight");
        match.Advance(2);
        TestAssert.True(match.Log.Killed.Contains(made[0]), "gone after the hit");
    }

    // 17 of 17 in 3.11 and 3.12: half a second less than the cooldown.
    [Check("scripting.sweep-312-help-pix-stays-half-a-second-less-than-its-cooldown")]
    public static void Pix()
    {
        using var match = Arena("Lulu");
        TestAssert.True(match.Cast(2, match.Ally), "Help, Pix! casts");
        for (var step = 0; step < 30 && !Holds(match.Ally, "LuluFaerieAttackAid"); step++) match.Advance(Step);
        var aid = Buff(match.Ally, "LuluFaerieAttackAid")!.ExpiresAt;
        TestAssert.Near(9.5, aid, 0.1, $"half a second less than {10 * (1 + match.Hero.CooldownMod):0.0}");
    }

    // 3.11: trundle_q_buff twice, on the bones of the club, both gone with the bonus.
    [Check("scripting.sweep-312-chomp-lights-both-ends-of-the-club")]
    public static void Club()
    {
        using var match = Arena("Trundle", gap: 120);
        TestAssert.True(match.Cast(0), "Chomp casts");
        match.Hero.AttackTarget = match.Foe.NetId;
        match.Advance(2);
        match.Hero.AttackTarget = 0;
        TestAssert.Equal(2, Made(match, "trundle_q_buff.troy").Count, "one on each bone");
        match.Foe.Position = new Position2(12000, 12000);
        match.Advance(9);
        TestAssert.Equal(0, Made(match, "trundle_q_buff.troy").Count(id => !match.Log.Killed.Contains(id)), "none is left");
    }

    // The impact of Vorpal Blade shows on the unit it kills; the heal of a kill is for the blade's own kill.
    [Check("scripting.sweep-312-vorpal-blade-shows-on-what-it-kills")]
    public static void Vorpal()
    {
        foreach (var early in new[] { false, true })
        {
            using var match = Arena("Shen", gap: 3000);
            var minion = LaneMinion(match, new Position2(7400, 7000));
            minion.Created = true;
            minion.Health = 1;
            match.Hero.Health = match.Hero.MaxHealth / 2;
            var health = match.Hero.Health;
            TestAssert.True(match.Cast(0, minion), "Vorpal Blade casts");
            match.Advance(0.3);
            if (early) match.Runtime.SpellCombat.ApplyDamage(match.Foe, minion, 1000, DamageType.True, DamageSourceKind.Spell);
            match.Advance(1.0);
            TestAssert.False(minion.Alive, "the minion is dead");
            TestAssert.Equal(1, Made(match, "shen_vorpalStar_tar.troy").Count, early ? "it lands on the body" : "it shows on the kill");
            if (early) TestAssert.Near(health, match.Hero.Health, 5.0, "no heal for another's kill");
            else TestAssert.True(match.Hero.Health > health + 1, "the kill heals");
        }
    }

    // Animations by skin: Jarvan IV (skin 5) runs with Run2 under his shield, Udyr with Run2 (Summon in Spirit Guard) for 2.25 s of the bear stance and never
    // another idle, Maokai (skin 4) stands in Respawn until his first step.
    [Check("scripting.sweep-312-the-animations-replaced-in-the-replays")]
    public static void Replacements()
    {
        foreach (var skin in new[] { 0, 5 })
        {
            using var match = Arena("JarvanIV", skin: skin);
            TestAssert.True(match.Cast(1), "Golden Aegis casts");
            match.Advance(0.5);
            TestAssert.Equal(skin == 5 ? "Run2" : null, Replaced(match.Hero, "Run"), $"Jarvan IV, skin {skin}");
        }
        foreach (var skin in new[] { 0, 3 })
        {
            using var match = Arena("Udyr", skin: skin);
            TestAssert.True(match.Cast(2), "Bear Stance casts");
            match.Advance(0.5);
            TestAssert.Equal(skin == 3 ? "Summon" : "Run2", Replaced(match.Hero, "Run"), $"Udyr, skin {skin}");
            TestAssert.True(Replaced(match.Hero, "Idle1") is null, "his idle is his own");
            match.Advance(2.5);
            TestAssert.True(Replaced(match.Hero, "Run") is null, $"Udyr, skin {skin}: over after 2.25 s");
        }
        using (var match = Arena("Maokai", skin: 4))
        {
            match.Runtime.SpellCombat.ApplyDamage(match.Foe, match.Hero, 100000, DamageType.True, DamageSourceKind.Spell);
            for (var second = 0; second < 90 && !(match.Hero.Alive && second > 1); second++) match.Advance(1);
            match.Advance(1);
            TestAssert.True(match.Hero.Alive, "Maokai is back");
            TestAssert.Equal("Respawn", Replaced(match.Hero, "Idle1"), "he stands in Respawn");
            Amberline.Simulation.Spells.PostponedHeroOrders.SendMoveOrder(match.Runtime.Spells, match.Hero, new Position2(match.Hero.Position.X + 600, match.Hero.Position.Z + 600));
            match.Advance(1);
            TestAssert.True(Replaced(match.Hero, "Idle1") is null, "until he walks");
        }
    }
}

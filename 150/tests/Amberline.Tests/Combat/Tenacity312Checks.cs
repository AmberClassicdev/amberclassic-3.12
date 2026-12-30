using Amberline.Core;
using Amberline.Scripting.BuildingBlocks.Runtime;
using Amberline.Simulation;
using Amberline.Simulation.Spells.Bb;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Tenacity, one rule for every source (patch notes V3.01; mPercentCCReduction and the durations of the enemy buffs in the 3.11 to 3.13 replays):
/// the sources multiply, and a control never goes under 0.3 s.
/// </summary>
public static class Tenacity312Checks
{
    [Check("combat.tenacity-sources-multiply-312")]
    public static void SourcesMultiply()
    {
        foreach (var (champion, buff, slot, rank, boots, foeNear, want) in new[]
        {
            ("Annie", "", -1, 0, false, true, 0.0), ("Annie", "", -1, 0, true, true, 0.35), ("Annie", "SummonerBoost", -1, 0, true, true, 0.7725),
            ("Garen", "GarenW", 1, 1, false, true, 0.3), ("Garen", "GarenW", 1, 1, true, true, 0.545),
            ("DrMundo", "BurningAgony", 1, 3, false, true, 0.2), ("DrMundo", "BurningAgony", 1, 3, true, true, 0.48),
            ("Irelia", "", -1, 0, false, false, 0.0), ("Irelia", "", -1, 0, false, true, 0.1), ("Irelia", "", -1, 0, true, true, 0.415),
        })
        {
            using var match = Ready(champion, boots, foeNear);
            if (slot >= 0) match.Hero.SpellRanks[slot] = rank;
            if (buff.Length > 0) ScriptBuff(match.Runtime, match.Hero, buff, 30.0);
            match.Advance(1.5);
            var name = $"{champion}, {buff}, boots {boots}, enemy near {foeNear}";
            TestAssert.Near(want, match.Hero.Hardness, 1e-6, name + ": tenacity");
            foreach (var type in new[] { BbBuffType.BUFF_Stun, BbBuffType.BUFF_Silence })
                TestAssert.Near(2.0 * (1.0 - want), Lasts(match, type, 2.0), 1e-6, $"{name}: {type} of 2 s");
        }
    }

    [Check("combat.tenacity-shortens-controls-not-below-three-tenths-312")]
    public static void Types()
    {
        using var match = Ready("Annie", boots: true, foeNear: true);
        match.Advance(0.5);
        // Stun, silence, taunt, slow, snare, fear, charm, blind, flee.
        foreach (var type in new[] { 5, 7, 8, 10, 11, 21, 22, 25, 28 })
        {
            TestAssert.Near(0.65, Lasts(match, (BbBuffType)type, 1.0), 1e-6, $"type {type}, 1 s");
            TestAssert.Near(0.3, Lasts(match, (BbBuffType)type, 0.25), 1e-6, $"type {type}, 0.25 s");
        }
        // Damage over time, near sight, poison, suppression, shred, knock-up, knock-back.
        foreach (var type in new[] { 12, 19, 23, 24, 27, 29, 30 })
            TestAssert.Near(1.0, Lasts(match, (BbBuffType)type, 1.0), 1e-6, $"type {type}, 1 s");
    }

    [Check("combat.authored-champions-carry-the-internal-buffs-312")]
    public static void InternalBuffs()
    {
        // The 1.0.0.132 character scripts all add the two; these five have scripts of their own.
        foreach (var champion in new[] { "Lulu", "Rengar", "Varus", "Ziggs", "Zyra" })
        {
            using var match = Ready(champion, boots: false, foeNear: true);
            foreach (var name in new[] { "APBonusDamageToTowers", "ChampionChampionDelta" })
                TestAssert.True(match.Hero.Buffs.Any(buff => string.Equals(buff.Name, name, StringComparison.OrdinalIgnoreCase)), $"{champion} carries {name}");
        }
    }

    private static Match Ready(string champion, bool boots, bool foeNear)
    {
        var match = new Match(champion, foeChampion: "Sivir");
        if (boots) match.Hero.Inventory = [new InventorySlot(3111), null, null, null, null, null];
        match.Foe.Position = new Position2(match.Hero.Position.X + (foeNear ? 500 : 6000), match.Hero.Position.Z);
        match.Advance(1.5);
        return match;
    }

    private static double Lasts(Match match, BbBuffType type, double seconds)
    {
        var buff = match.Runtime.Spells.UnitScripts!.Buffs!.Add(new BbBuffRequest(match.Hero, match.Foe, "TenacityCheck" + (int)type,
            (int)BbBuffAddType.BUFF_REPLACE_EXISTING, (int)type, 1, seconds, 0.0, false, new BbTable()))
            ?? throw new InvalidOperationException($"the enemy's buff of type {type} was not placed");
        var left = buff.ExpiresAt;
        match.Hero.Buffs.Remove(buff);
        return left;
    }
}

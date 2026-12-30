using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>What only touches a champion's own heals: Crystal Scar's aura (patch notes V1.0.0.153) and Spirit Visage (3.12 item text, "self-healing").</summary>
public static class SelfHeal312Checks
{
    [Check("authored312.self-heal-auras-leave-the-heals-of-allies-alone")]
    public static void AuraAndVisage()
    {
        // Primal Surge, rank 1, no ability power: 50.
        foreach (var (map, item, own, ally) in new[] { (1, 0, 50.0, 50.0), (8, 0, 40.0, 50.0), (1, 3065, 60.0, 50.0) })
        {
            TestAssert.Near(own, Heal(map, item, self: true), 1.0, $"map {map}, item {item}: on herself");
            TestAssert.Near(ally, Heal(map, item, self: false), 1.0, $"map {map}, item {item}: on an ally");
        }
    }

    private static double Heal(int map, int item, bool self)
    {
        using var match = new Match("Nidalee", foeChampion: "Sivir", mapId: map);
        match.Hero.SpellRanks[2] = 1;
        var target = self ? match.Hero : match.Ally;
        if (item != 0) target.Inventory = [new InventorySlot(item), null, null, null, null, null];
        match.Advance(1.5);
        match.Refill();
        target.Health = 200;
        var regeneration = target.HealthRegen;
        TestAssert.True(match.Cast(2, target), "Primal Surge is cast");
        var gained = 0.0;
        for (var step = 0; step < 30; step++)
        {
            var health = target.Health;
            match.Advance(Step);
            gained = Math.Max(gained, target.Health - health - regeneration * Step);
        }
        return gained;
    }
}

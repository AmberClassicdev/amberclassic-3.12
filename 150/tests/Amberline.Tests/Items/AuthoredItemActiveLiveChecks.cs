using Amberline.Core;
using Amberline.Simulation;
using Amberline.Simulation.Combat;

namespace Amberline.Tests;

public static partial class ChampionLiveRegressionChecks
{
    // The active of Locket of the Iron Solari (150/scripts/Spells/IronStylus.lua), through the same item request the shipped actives' live
    // checks use. Blade of the Ruined King's is in Items312Checks.

    [Check("items.authored150.locket-active-shields")]
    public static void LocketActiveShieldsTheHolder()
    {
        using var match = new Match("Annie", Team.Order);
        var hero = match.Hero(0);
        var enemy = match.Hero(1);
        hero.Inventory = [new InventorySlot(3190), null, null, null, null, null];
        match.Runtime.Tick(0.01);
        match.Cast(0, 4, hero);
        match.Runtime.Tick(0.01);
        TestAssert.True(hero.Buffs.Any(b => b.Name == "IronStylusBuff"), "the holder is shielded");
        TestAssert.Near(60, hero.ItemCooldowns[0], 0.1, "60 second cooldown");
        var before = hero.Health;
        TestAssert.True(match.Runtime.Combat.ApplyHit(enemy.NetId, hero.NetId, 100, DamageType.True, DamageSourceKind.Spell), "the hit lands");
        // Level 1: 50 + 10 absorbed of the 100.
        TestAssert.Near(before - 40, hero.Health, 1.0, "the shield takes 60");
        TestAssert.False(hero.Buffs.Any(b => b.Name == "IronStylusBuff"), "a spent shield ends");
        // "Eclipsed" (the 1.0.0.150 tooltip of IronStylusCheck): within 8 seconds a second Locket shield is halved.
        TestAssert.True(hero.Buffs.Any(b => b.Name == "IronStylusCheck"), "the holder is marked for 8 seconds");
        hero.ItemCooldowns[0] = 0;
        match.Cast(0, 4, hero);
        match.Runtime.Tick(0.01);
        before = hero.Health;
        TestAssert.True(match.Runtime.Combat.ApplyHit(enemy.NetId, hero.NetId, 100, DamageType.True, DamageSourceKind.Spell), "the second hit lands");
        TestAssert.Near(before - 70, hero.Health, 1.0, "the second shield takes 30");
    }
}

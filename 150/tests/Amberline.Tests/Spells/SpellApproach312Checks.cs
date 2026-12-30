using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation;

namespace Amberline.Tests;

/// <summary>3.12: the walk into range of a cast aimed at a unit that walks away, and of an item (SpellSystem.ApproachDepth312, ApproachForItem).</summary>
public static partial class ChampionLiveRegressionChecks
{
    private const double Step312 = 1.0 / 30.0;

    /// <summary>A caster and an enemy <paramref name="gap"/> units up the middle lane, in sight for the whole check.</summary>
    private static (Match Match, Entity Hero, Entity Target) Approach312(string champion, double gap)
    {
        var match = new Match(champion, Team.Order);
        var hero = match.Hero(0);
        var target = match.Hero(1);
        hero.SummonerSpells = ["SummonerDot", "SummonerExhaust"];
        hero.Position = new Position2(4500, 4500);
        target.Position = Along312(hero.Position, gap);
        match.Runtime.World.TimedVisionBubbles.Add(new TimedVisionBubble(
            match.Runtime.World.Allocate(UnitType.Missile), Team.Order, new Position2(7000, 7000), 6000, 60));
        match.Runtime.Delivery.Flush();
        match.Clear();
        return (match, hero, target);
    }

    private static Position2 Along312(Position2 from, double distance) =>
        from + new Position2(distance * Math.Sqrt(0.5), distance * Math.Sqrt(0.5));

    /// <summary>Steps the match until the cast's answer; the distance at that step, or null after <paramref name="seconds"/>.</summary>
    private static double? UntilCast312(Match match, Entity hero, Entity target, double heroSpeed, double targetSpeed, double seconds,
        string what)
    {
        for (var t = 0.0; t < seconds; t += Step312)
        {
            hero.Speed = heroSpeed;
            target.Speed = targetSpeed;
            match.Runtime.Tick(Step312);
            if (match.Captures[0].Packets.Any(packet => Opcode(packet) == 0xBE)) return Distance(hero.Position, target.Position);
            TestAssert.True(hero.PendingCast is null || hero.Waypoints.Count > 0, $"{what}: the hero stands at {t:0.00} s before the cast");
        }
        return null;
    }

    [Check("spells-312-approach-unit-walking-away")]
    public static void UnitCastReachesAUnitThatWalksAway()
    {
        foreach (var (champion, slot, summoner, range) in new[]
        {
            ("Annie", 0, true, 600.0), ("Annie", 1, true, 550.0), ("Annie", 0, false, 625.0), ("LeeSin", 3, false, 375.0),
        })
        foreach (var ratio in new[] { 0.0, 0.7, 0.95 })
        {
            var what = $"{champion} {(summoner ? "summoner " : "")}{slot} on a unit at {ratio} of the hero's speed";
            var (match, hero, target) = Approach312(champion, range + 60.0);
            using var _ = match;
            if (ratio > 0.0) match.Move(1, Along312(target.Position, 4500));
            match.Cast(0, slot, target, summoner);
            // The planner may move the end to a free cell nearer the target.
            TestAssert.True(Distance(hero.Waypoints[^1], target.Position) <= range / 2.0 + 15.0, $"{what}: the walk goes to half the range");
            var gap = UntilCast312(match, hero, target, 345, 345 * ratio, 12, what);
            TestAssert.True(gap is not null, $"{what}: the cast goes off");
            TestAssert.True(gap <= range + 1.0, $"{what}: cast at {gap:0.0}, range {range}");
            TestAssert.True(hero.PendingCast is null && hero.Waypoints.Count == 0, $"{what}: the cast ends the walk");
        }
    }

    [Check("spells-312-item-out-of-range-walks")]
    public static void ItemUsedOutOfRangeWalksIntoRange()
    {
        foreach (var ratio in new[] { 0.0, 0.9 })
        {
            var (match, hero, target) = Approach312("Annie", 660);
            using var _ = match;
            hero.Inventory = [new InventorySlot(3153), null, null, null, null, null];
            if (ratio > 0.0) match.Move(1, Along312(target.Position, 4500));
            match.Cast(0, 4, target);
            TestAssert.True(hero.PendingCast is not null && hero.ItemCooldowns[0] == 0.0, "the item waits for its range");
            var gap = UntilCast312(match, hero, target, 345, 345 * ratio, 8, "Blade of the Ruined King");
            // 450 between the two bodies: Riot's replays have it used at up to 578 units.
            TestAssert.True(gap is > 500 and < 585, $"Blade of the Ruined King used at {gap:0.0}");
            TestAssert.True(hero.PendingCast is null && hero.Waypoints.Count == 0 && hero.ItemCooldowns[0] > 0.0, "used once, and the walk ends");
        }
        {
            var (match, hero, target) = Approach312("Annie", 550);
            using var _ = match;
            hero.Inventory = [new InventorySlot(3153), null, null, null, null, null];
            match.Cast(0, 4, target);
            TestAssert.True(hero.PendingCast is null && hero.ItemCooldowns[0] > 0.0, "550 units is in reach: the range is measured between the bodies");
        }
        {
            var (match, hero, target) = Approach312("Annie", 3000);
            using var _ = match;
            hero.Inventory = [new InventorySlot(2044, 1), null, null, null, null, null];
            var point = Along312(hero.Position, 800);
            match.CastGround(0, point, 4);
            TestAssert.True(hero.PendingCast is not null && hero.Inventory[0] is not null, "the ward waits for its range");
            match.Move(0, Along312(hero.Position, -400));
            TestAssert.True(hero.PendingCast is null, "a click replaces the walk to the ward's point");
            match.CastGround(0, point, 4);
            for (var t = 0.0; t < 4 && hero.Inventory[0] is not null; t += Step312) match.Runtime.Tick(Step312);
            TestAssert.True(hero.Inventory[0] is null, "the ward is placed");
            TestAssert.Near(600, Distance(hero.Position, point), 25, "at the edge of its range");
            TestAssert.True(match.Runtime.World.Entities.Values.Any(unit => unit.IsWard && Distance(unit.Position, point) < 60), "at the point");
        }
    }

    [Check("spells-312-item-swapped-on-the-way")]
    public static void AnotherItemInTheSlotIsNotUsed()
    {
        var (match, hero, target) = Approach312("Annie", 900);
        using var _ = match;
        hero.Inventory = [new InventorySlot(3153), new InventorySlot(3144), null, null, null, null];
        match.Cast(0, 4, target);
        TestAssert.True(hero.PendingCast is not null, "walks into range");
        hero.Inventory = [new InventorySlot(3144), new InventorySlot(3153), null, null, null, null];
        match.Runtime.Spells.Tick(0.01);
        TestAssert.True(hero.PendingCast is null && hero.ItemCooldowns[0] == 0.0 && hero.ItemCooldowns[1] == 0.0, "the use is dropped");
    }

    [Check("spells-312-approach-ends-in-fog")]
    public static void ItemAndSummonerWalkEndWhenTheTargetLeavesSight()
    {
        foreach (var item in new[] { false, true })
        {
            var (match, hero, target) = Approach312("Annie", 1500);
            using var _ = match;
            hero.Inventory = [new InventorySlot(3153), null, null, null, null, null];
            match.Cast(0, item ? 4 : 0, target, summoner: !item);
            TestAssert.True(hero.PendingCast is not null, "walks toward a visible target");
            match.Runtime.World.TimedVisionBubbles.Clear();
            target.Position = new Position2(11000, 4500);
            match.Runtime.Delivery.Flush();
            TestAssert.False(match.Runtime.Session.Participants[0].View.Visible.Contains(target.NetId), "the target is out of sight");
            match.Runtime.Spells.Tick(0.01);
            TestAssert.True(hero.PendingCast is null, "losing sight ends the approach");
        }
    }
}

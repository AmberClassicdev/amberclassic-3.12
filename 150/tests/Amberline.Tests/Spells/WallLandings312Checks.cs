using Amberline.Core;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Where teleports and dashes end around terrain in 3.12 (<c>MovementSystem.Landing312.cs</c>). Origins, cursors and landings are those of 3.11 and
/// 3.12 replays on Summoner's Rift; a landing on the wire is a multiple of 2, so 6 units of slack cover it.
/// </summary>
public static class WallLandings312Checks
{
    private const double Slack = 6.0;

    private static double Gap(Position2 a, Position2 b) => Math.Sqrt((a.X - b.X) * (a.X - b.X) + (a.Z - b.Z) * (a.Z - b.Z));

    private static void Near(double x, double z, Position2 actual, string what, double slack = Slack) =>
        TestAssert.True(Gap(new Position2(x, z), actual) <= slack, $"{what}: expected ({x}, {z}), got ({actual.X:0}, {actual.Z:0})");

    private static Match Ready(string champion, double x, double z, int rank = 1)
    {
        var match = new Match(champion);
        match.Hero.Position = match.Runtime.Movement.ClientAnchor(new Position2(x, z));
        for (var i = 0; i < rank; i++) match.Learn(1);
        match.Refill();
        match.Advance(0.2);
        return match;
    }

    /// <summary>The place a dash of <paramref name="champion"/> ends, cast from a point toward another.</summary>
    private static Position2 Dash(string champion, int slot, double x, double z, double toX, double toZ, double wait = 1.5)
    {
        using var match = Ready(champion, x, z);
        var aim = new Position2(toX, toZ);
        match.Foe.Position = new Position2(1000.0, 1000.0);
        TestAssert.True(match.Cast(slot, at: aim), $"{champion} casts slot {slot}");
        match.Advance(wait);
        return match.Hero.Position;
    }

    [Check("spells-312-flash-into-terrain-lands-where-the-replays-do")]
    public static void FlashIntoTerrain()
    {
        using var match = new Match("Riven");
        foreach (var (x, z, toX, toZ, endX, endZ) in new[]
                 {
                     (8295.0, 6515.0, 8730.0, 7029.0, 8635.0, 6905.0), (1544, 11281, 1239, 10332, 1445, 10957), (8018, 7221, 8901, 6877, 8439, 7111),
                     (10026, 3089, 9010, 4072, 9551, 3171), (11680, 6643, 12030, 7181, 11987, 7059), (6381, 9867, 6578, 10383, 6737, 10453),
                     (518, 10837, -34, 10028, 377, 10471), (11095, 10313, 10778, 9812, 10849, 9921), (8207, 2034, 8755, 1602, 8641, 1767),
                     (5838, 11350, 5604, 12492, 5829, 11799),
                 })
        {
            match.Hero.Position = new Position2(x, z);
            Near(endX, endZ, match.Runtime.Spells.CorrectTeleportDestination(match.Hero, new Position2(toX, toZ), 400.0), $"Flash from ({x}, {z})");
        }
    }

    [Check("spells-312-teleport-to-free-ground-keeps-the-point-beside-a-wall")]
    public static void TeleportKeepsAFreePoint()
    {
        using var match = new Match("Riven");
        var grid = match.Runtime.Navigation;
        var tested = 0;
        for (var x = 3000.0; x < 11000.0; x += 130.0)
        for (var z = 3000.0; z < 11000.0; z += 130.0)
        {
            var point = match.Runtime.Movement.ClientAnchor(new Position2(x, z));
            if (!grid.IsMovementWalkable(point) || grid.PointClearance(point, 40.0) >= 30.0) continue;
            tested++;
            TestAssert.Equal(point, match.Runtime.Movement.TeleportLanding(point), "a free point beside a wall is the landing");
        }
        TestAssert.True(tested > 50, $"points beside a wall were tested ({tested})");
    }

    /// <summary>
    /// Living Shadow. Eight 3.12 replays, 422 casts, 415 within 12 units of the rule of ZedShadowDash.lua: 20 of 20 clicks at 37 to 373 go 400 when that
    /// point is free (clicks at 381, 390 and 393 are kept), 375 of 381 other free points are kept whatever terrain lies between, 4 of 4 blocked ones go
    /// 40 farther when that is free, 16 of 17 others come back to the first free point. The seven others are not explained, so not written. 54 casts go 595 to 600:
    /// the limit is CastRange 600, not CastRangeDisplayOverride 550.
    /// </summary>
    [Check("spells-312-living-shadow-stands-where-the-replays-put-it")]
    public static void LivingShadow()
    {
        foreach (var (x, z, toX, toZ, endX, endZ, what) in new[]
                 {
                     (3291.0, 6222.0, 3171.0, 6274.0, 2924.0, 6380.0, "a near click goes 400"), (6506, 6833, 6601, 6926, 6792, 7112, "a near click goes 400"),
                     (1370, 11171, 1542, 11502, 1554, 11526, "a click at 373 goes 400"),
                     (9301, 6168, 9320, 6755, 9320, 6755, "over 500 of wall"), (10045, 6415, 10610, 6562, 10610, 6562, "over 515 of wall"),
                     (5934, 5077, 6417, 5265, 6454, 5280, "in the wall, 40 farther"), (10862, 6087, 10560, 6558, 10539, 6592, "in the wall, 40 farther"),
                     (2835, 6981, 3223, 6564, 3101, 6696, "in the wall, back"), (997, 1115, 1188, 1352, 1016, 1138, "near click in a thick wall, back"),
                 })
        {
            using var match = Ready("Zed", x, z);
            match.Foe.Position = new Position2(1000.0, 13000.0);
            TestAssert.True(match.Cast(1, at: new Position2(toX, toZ)), "W casts");
            match.Advance(0.5);
            var shadow = match.Runtime.World.Entities.Values.Single(unit => unit.StatCharacterName == "ZedShadow");
            Near(endX, endZ, shadow.Position, $"Living Shadow from ({x}, {z}), {what}", 12.0);
            TestAssert.True(match.Cast(1), "W again");
            match.Advance(0.3);
            Near(endX, endZ, match.Hero.Position, $"the swap from ({x}, {z}), {what}", 14.0);
        }
    }

    [Check("spells-312-blocked-dash-end-goes-back-by-100-with-sides")]
    public static void BlockedDashEnds()
    {
        Near(10105, 8487, Dash("Graves", 2, 9779, 8507, 10603, 8460), "Quickdraw, 100 back");
        Near(7021, 9441, Dash("Graves", 2, 6699, 9393, 7415, 9391), "Quickdraw, 100 back and 50 aside");
        Near(7305, 10435, Dash("Graves", 2, 7337, 10191, 6829, 11027), "Quickdraw, 200 back and 100 aside");
        Near(4441, 8001, Dash("Renekton", 2, 4367, 7743, 4962, 8518), "Slice, 200 back and 100 aside");
        Near(10621, 10035, Dash("Renekton", 2, 10909, 9835, 10255, 10289), "Slice, 100 back");
        Near(4971, 7297, Dash("Leblanc", 1, 4469, 7319, 5131, 7226), "Distortion, 100 back and 50 aside");
        Near(8945, 6099, Dash("Leblanc", 1, 8451, 6225, 9129, 6189), "Distortion, 100 back and 100 aside");
        Near(3671, 7579, Dash("Gragas", 2, 3367, 7183, 3732, 7661), "Body Slam, 100 back");
    }

    [Check("spells-312-dark-flight-into-a-wall-lands-where-the-replays-do")]
    public static void DarkFlight()
    {
        foreach (var (x, z, toX, toZ, endX, endZ, what) in new[]
                 {
                     (11705.0, 3180.0, 12858.0, 3222.0, 12437.0, 3169.0, "far click, past the range"), (5817, 10657, 6855, 11506, 6395, 11161, "far click, thick wall"),
                     (4263, 7217, 3528, 7768, 3707, 7653, "far click"), (7562, 11777, 7268, 10892, 7295, 11163, "far click, to the side"),
                     (5763, 4712, 5780, 5480, 5749, 5415, "far click"), (7907, 3041, 7963, 2723, 7917, 2685, "click in the wall"),
                     (10297, 1729, 10061, 1581, 10017, 1539, "click in the wall"), (6544, 9898, 6317, 9947, 6291, 9933, "click in a thin wall"),
                     (4317, 7248, 3785, 7286, 3757, 7231, "click in the wall, to the side"),
                     (8974, 2260, 10054, 1573, 9099, 2181, "deep terrain: his own side"),
                 })
            Near(endX, endZ, Dash("Aatrox", 0, x, z, toX, toZ, 0.8), $"Dark Flight from ({x}, {z}), {what}");
    }

    [Check("spells-312-dark-flight-beside-a-wall-rises-and-leaves")]
    public static void DarkFlightBackToTheWall()
    {
        // The rise of the replays: 50 ahead with a wall 50 behind him (the first two), 50 back when his body only brushes the wall there. The search the
        // short moves use found no room for the last two: a rise of no length, and he paid for a flight that never left.
        foreach (var (x, z, toX, toZ, riseX, riseZ) in new[]
                 {
                     (6500.0, 12701.0, 6185.0, 13210.0, 6475.0, 12743.0), (1899, 11511, 1438, 11768, 1857, 11535),
                     (3529, 6004, 3469, 6189, 3545, 5957), (12762, 6062, 12845, 6394, 12749, 6015),
                 })
        {
            using var match = Ready("Aatrox", x, z);
            match.Foe.Position = new Position2(1000.0, 1000.0);
            TestAssert.True(match.Cast(0, at: new Position2(toX, toZ)), "Aatrox casts");
            match.Advance(0.1);
            TestAssert.True(match.Hero.ForcedMove is not null, $"he rises from ({x}, {z})");
            Near(riseX, riseZ, match.Hero.ForcedMove!.Destination, $"the rise from ({x}, {z})");
            match.Advance(0.7);
            Near(toX, toZ, match.Hero.Position, $"Dark Flight from ({x}, {z})");
        }
    }

    [Check("spells-312-valor-and-tumble-cross-to-a-free-end-only")]
    public static void ValorAndTumble()
    {
        // Free end behind 150 units of wall; behind 85; blocked end, whose walls start 190 and 180 units ahead.
        Near(7277, 9377, Dash("Riven", 2, 7039, 9451, 7277, 9377, 0.5), "Valor crosses to a free end");
        Near(6973, 10665, Dash("Riven", 2, 7217, 10709, 6973, 10665, 0.5), "Valor crosses to a free end, second wall");
        var stopped = Gap(new Position2(7471, 9331), Dash("Riven", 2, 7471, 9331, 7669, 9179, 0.5));
        TestAssert.True(stopped is > 150.0 and < 195.0, $"Valor stops at the wall when its end is blocked ({stopped:0})");
        Near(5929, 12547, Dash("Vayne", 0, 5637, 12477, 5929, 12547, 0.6), "Tumble crosses to a free end");
        stopped = Gap(new Position2(9735, 6521), Dash("Vayne", 0, 9735, 6521, 9439, 6473, 0.6));
        TestAssert.True(stopped is > 170.0 and < 225.0, $"Tumble stops at the wall when its end is blocked ({stopped:0})");
    }

    [Check("spells-312-only-the-third-broken-wings-leaps-a-wall")]
    public static void BrokenWings()
    {
        foreach (var (x, z, endX, endZ) in new[]
                 {
                     (2799.0, 9203.0, 3157.0, 9271.0), (3047, 9799, 2689, 9535), (2525, 5731, 2915, 6051), (2687, 9633, 3051, 9807),
                     (6677, 8549, 6467, 8277), (7045, 8813, 7359, 9097),
                 })
        {
            using var match = Ready("Riven", x, z);
            match.Foe.Position = new Position2(1000.0, 1000.0);
            var start = match.Hero.Position;
            for (var strike = 1; strike <= 3; strike++)
            {
                match.Hero.Position = start;
                // Broken Wings dashes the way she faces: she faces the wall, as she would walking to it.
                var length = Math.Sqrt((endX - start.X) * (endX - start.X) + (endZ - start.Z) * (endZ - start.Z));
                match.Hero.Facing = new Position2((endX - start.X) / length, (endZ - start.Z) / length);
                TestAssert.True(match.Cast(0, at: new Position2(endX, endZ)), $"strike {strike} is cast");
                match.Advance(0.6);
                if (strike == 3) Near(endX, endZ, match.Hero.Position, $"third strike from ({x}, {z})", 14.0);
                else
                {
                    // Every point of the way to the landing is floor: the strike has not crossed.
                    var end = match.Hero.Position;
                    for (var share = 0.0; share <= 1.0; share += 0.05)
                        TestAssert.True(match.Runtime.Navigation.IsMovementWalkable(new Position2(start.X + (end.X - start.X) * share,
                            start.Z + (end.Z - start.Z) * share)), $"strike {strike} from ({x}, {z}) stays on its side");
                }
            }
            TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failed");
        }
    }

    [Check("spells-312-a-hero-landed-against-a-wall-can-walk-away")]
    public static void WalksAwayFromTheWall()
    {
        using var match = new Match("Riven");
        match.Hero.Position = match.Runtime.Spells.CorrectTeleportDestination(match.Hero,
            new Position2(8641.0, 1767.0));
        var from = match.Hero.Position;
        match.Runtime.Movement.SetMoveOrder(match.Hero.NetId, new Position2(8207.0, 2034.0));
        match.Advance(1.0);
        TestAssert.True(Gap(from, match.Hero.Position) > 100.0, $"the hero left the wall ({Gap(from, match.Hero.Position):0})");
    }
}

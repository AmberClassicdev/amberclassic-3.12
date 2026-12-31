using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation.Ai;
using Amberline.Simulation.Minions;

namespace Amberline.Tests;

/// <summary>
/// Batch 556 (TT-3): Map4's (Twisted Treeline) minion lanes come from its shipped scene (<see cref="MapLayout.FromScene"/>): the lanes it
/// ships barracks on, each a barracks spawn marker, the scene's <c>__NAV_&lt;lane&gt;0&lt;n&gt;</c> markers and the enemy's marker. The expected
/// points are lane B's independent reading (.artifacts/overnight-20261101/analysis-B-evidence/Map4-scb-centralpoints.txt, scb_central.py).
/// Summoner's Rift's lanes are Map1's markers with the reviewed port's detours and nudges (batch 595, MapLayout.SummonersRift).
/// 1.0.0.150 line's copy: the 150 data still ships LEVELS/Map4, so its files are read here, but no game is played on map 4 (the Twisted
/// Treeline of 1.0.0.150 is map 10), so the host's 3v3 match on Map4 (map4.bots-push-only-the-two-lanes) is not part of this copy.
/// </summary>
public static class Map4LaneChecks
{
    [Check("map4.summoners-rift-lanes-unchanged")]
    public static void SummonersRiftLanesStayTheReviewedLiterals()
    {
        var map1 = GameDataPaths.Default.ForMap(GameMaps.Normal);
        var literal = MapLayout.For(map1);
        // Map 8 keeps Summoner's Rift's lane tables (it never walks them: its lane waves are off). (1.0.0.150 ships no map 2, whose own
        // scene tables the 132 line checks here too.)
        var scar = MapLayout.For(GameDataPaths.Default.ForMap(GameMaps.CrystalScar));
        TestAssert.True(ReferenceEquals(literal.LanePaths, scar.LanePaths) && ReferenceEquals(literal.Lanes, scar.Lanes) &&
            ReferenceEquals(literal.LaneSpawnApproaches, scar.LaneSpawnApproaches), "map 8 keeps Summoner's Rift's lane tables");
        TestAssert.Equal("L,C,R", string.Join(",", literal.Lanes), "Summoner's Rift's three lanes");
        // The minions of twelve 3.12 replays make for the scene's own nodes: the two barracks and what lies between, no point of this port's own.
        TestAssert.Equal("18,17,18", string.Join(",", literal.Lanes.Select(lane => literal.LanePaths[lane].Count)), "Summoner's Rift's lane spines");
        foreach (var lane in literal.Lanes) TestAssert.Equal(new LaneSpawnApproach(1, 1), literal.LaneSpawnApproaches[lane], $"{lane} approaches");
        TestAssert.True(Distance(literal.LanePaths["L"].Single(node => Distance(node, new Position2(3952.4, 13376.9)) < 1.0), new Position2(3952.4, 13376.9)) < 0.1,
            "__NAV_L012 is where the replays' minions make for: the middle of its mesh");
        TestAssert.True(Distance(literal.LanePaths["C"][0], new Position2(1450, 1675)) < 1.0, "the Order centre spawn, measured on 1 015 minions");
        TestAssert.True(Distance(literal.LanePaths["R"][0], new Position2(1554, 1319)) < 1.0, "the Order right spawn, measured on 1 026 minions");

        // The generic scene reader is the rule Summoner's Rift's lanes follow.
        var scene = MapLayout.FromScene(map1);
        TestAssert.Equal("L,C,R", string.Join(",", scene.Lanes), "Map1's scene ships barracks on all three lanes");
        var centre = literal.LanePaths["C"];
        var markers = scene.LanePaths["C"];
        TestAssert.Equal(centre.Count, markers.Count, "the scene's centre lane is the literal's");
        for (var index = 1; index < markers.Count; index++)
            TestAssert.True(Distance(centre[index], markers[index]) < 0.01, $"centre lane point {index}");

        // An interior node the pathing grid refuses is walked to the nearest pathing cell (WaveScheduler.LaneRoute): never far off.
        foreach (var mapId in new[] { GameMaps.Normal })
        {
            var paths = GameDataPaths.Default.ForMap(mapId);
            var layout = MapLayout.For(paths);
            var grid = NavigationGrid.Load(paths, new NavigationGridSettings { Turrets = layout.Turrets, Structures = layout.StructureStamps });
            foreach (var lane in layout.Lanes)
            {
                var spine = layout.LanePaths[lane];
                for (var index = 1; index < spine.Count - 1; index++)
                    TestAssert.True(Distance(grid.ProjectToPathingFloor(spine[index]), spine[index]) <= 100.0, $"map {mapId} lane {lane}[{index}] is on or beside pathing floor");
            }
        }

        // Batch 578: the lane end's nearest-leg test (MinionAiSystem.PassedLaneEnd) keeps the half-plane's answer on every floor cell of maps
        // 1 and 2 within MAX_ENGAGE_DISTANCE (Minion.lua's 2500) of the lane. It differs only on another lane or the far jungle (a top-lane
        // Order minion standing in the bottom lane read as past its end), where the lane's minions do not walk.
        foreach (var mapId in new[] { GameMaps.Normal })
        {
            var floor = NavigationGrid.Load(GameDataPaths.Default.ForMap(mapId));
            var mapLayout = MapLayout.For(GameDataPaths.Default.ForMap(mapId));
            foreach (var team in new[] { Team.Order, Team.Chaos })
            foreach (var lane in mapLayout.Lanes)
            {
                var spine = mapLayout.LanePaths[lane];
                var approach = mapLayout.LaneSpawnApproaches[lane];
                var endIndex = team == Team.Order ? spine.Count - 1 - approach.Tail : approach.Head;
                var end = spine[endIndex];
                var forward = end - spine[endIndex + (team == Team.Order ? -1 : 1)];
                var (cells, nearest) = (0, double.PositiveInfinity);
                for (var row = 0; row < floor.CountY; row++)
                for (var column = 0; column < floor.CountX; column++)
                {
                    var cell = new NavCell(column, row);
                    if (!floor.IsMovementWalkable(cell)) continue;
                    var point = floor.CellToWorld(cell);
                    var plane = (point.X - end.X) * forward.X + (point.Z - end.Z) * forward.Z >= 0.0;
                    if (plane == MinionAiSystem.PassedLaneEnd(team, spine, endIndex, point)) continue;
                    cells++;
                    nearest = Math.Min(nearest, DistanceToPolyline(point, spine));
                }
                Console.WriteLine(FormattableString.Invariant($"map {mapId} {team} {lane}: {cells} floor cells answer differently, the nearest {nearest:0} from the lane"));
                TestAssert.True(nearest > MinionDefinitions.MaxEngageDistance,
                    $"map {mapId} {team} {lane}: the lane end keeps its answer within {MinionDefinitions.MaxEngageDistance} of the lane (nearest change {nearest:0})");
            }
        }
    }

    private static double DistanceToPolyline(Position2 point, IReadOnlyList<Position2> line)
    {
        var best = double.PositiveInfinity;
        for (var index = 1; index < line.Count; index++)
        {
            var (a, b) = (line[index - 1], line[index]);
            var ab = b - a;
            var t = Math.Clamp(((point.X - a.X) * ab.X + (point.Z - a.Z) * ab.Z) / (ab.X * ab.X + ab.Z * ab.Z), 0.0, 1.0);
            best = Math.Min(best, Distance(point, Lerp(a, b, t)));
        }
        return best;
    }

    private static Position2 Lerp(Position2 a, Position2 b, double t) => new(a.X + (b.X - a.X) * t, a.Z + (b.Z - a.Z) * t);

    private static double Distance(Position2 a, Position2 b) => Math.Sqrt((a.X - b.X) * (a.X - b.X) + (a.Z - b.Z) * (a.Z - b.Z));

    // Packets are not under test here: the sink only has to accept what the scheduler sends.
    private sealed class QuietPackets : IMinionPacketSink
    {
        public bool IsReferenceReady(Entity minion) => minion.Created;
        public bool TryGetClientPosition(Entity minion, out Position2 position)
        {
            position = default;
            return false;
        }
        public void SendCreate(Entity minion) { }
        public void SendVisibility(Entity minion) { }
        public void SendStats(Entity minion) { }
        public void SendWaypoints(Entity minion, IReadOnlyList<Position2> waypoints, long syncId, string reason) { }
        public void SendStop(Entity minion, long syncId, string reason) { }
        public void SendStopAttack(Entity minion, string reason) { }
    }
}

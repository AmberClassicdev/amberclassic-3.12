using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Replication;
using Amberline.Network.Sessions;
using Amberline.Simulation.Combat;

namespace Amberline.Tests;

/// <summary>
/// Batch 702 (community report, 7 November 2026: on the autumn rift a champion beside a wall, well inside the turret's range circle, is
/// not shot). The turrets stand where the client draws them (every map reads its own scene; Map2's turret meshes and grid are Map1's
/// bytes) and reach 750 plus the target's radius, so the cause was the sight gate: the turret's own line-of-sight test refused a
/// champion with a wall between him and the turret even while the turret's team had him on screen. Each check runs a production match
/// (the composition wires the team's sight), so it also proves the wiring.
/// </summary>
public static class TurretReachByWallChecks
{
    private const double Step = 1.0 / 30.0;

    /// <summary>
    /// Every lane turret of every map, against an enemy champion on every open, walkable 25-unit lattice point inside its attack reach
    /// (past its own 200-unit body), with a champion of the turret's team beside him, so the team sees him: the turret takes him.
    /// Before the batch the turret's own test refused 71 such points at Turret_T1_C_04 and 119 at Twisted Treeline's Turret_T1_L_02.
    /// </summary>
    [Check("combat.turret-shoots-champion-its-team-sees-beside-wall-every-map", Serial = true, TimeoutSeconds = 600)]
    public static void TurretShootsChampionItsTeamSeesOnEveryMap()
    {
        var failures = new List<string>();
        try
        {
            foreach (var mapId in new[] { GameMaps.Normal, GameMaps.Tutorial, GameMaps.TwistedTreeline2012, GameMaps.CrystalScar })
            {
                using var runtime = StartTwoSeatMatch(mapId);
                var grid = NavigationGrid.Load(GameDataPaths.Default.ForMap(mapId));
                foreach (var turret in LaneTurrets(runtime))
                {
                    var (enemy, ally) = Heroes(runtime, turret);
                    var reach = CombatService.AttackReach(turret, enemy);
                    int total = 0, missed = 0;
                    for (var dx = -reach; dx <= reach; dx += 25.0)
                    for (var dz = -reach; dz <= reach; dz += 25.0)
                    {
                        var point = turret.Position + new Position2(dx, dz);
                        var distance = Math.Sqrt(dx * dx + dz * dz);
                        if (distance > reach || distance < 200.0 || !grid.IsMovementWalkable(point) ||
                            grid.BrushIdAt(point, enemy.SelectionRadius) is not null)
                            continue;
                        enemy.Position = ally.Position = point;
                        total++;
                        if (runtime.Combat.AcquireTurretTarget(turret) != enemy) missed++;
                    }
                    if (missed > 0) failures.Add($"map {mapId} {turret.Name}: {missed}/{total} seen points not taken");
                }
            }
        }
        finally
        {
            GameData.ConfigureDefault(GameDataPaths.Default);
        }
        TestAssert.True(failures.Count == 0, "the turret takes every champion its team sees in reach: " + string.Join(" | ", failures));
    }

    private static Entity[] LaneTurrets(MatchRuntime runtime) => runtime.World.Entities.Values
        .Where(unit => unit.UnitType == UnitType.Turret && MapDefinitions.Layout.TurretTiers.ContainsKey(unit.Name) &&
            !TurretRules.IsShrineTurret(unit))
        .OrderBy(unit => unit.Name, StringComparer.Ordinal).ToArray();

    private static (Entity Enemy, Entity Ally) Heroes(MatchRuntime runtime, Entity turret) =>
        (runtime.World.Heroes().Single(hero => hero.Team != turret.Team), runtime.World.Heroes().Single(hero => hero.Team == turret.Team));

    private static MatchRuntime StartTwoSeatMatch(int mapId)
    {
        var paths = GameDataPaths.Default.ForMap(mapId);
        GameData.ConfigureDefault(paths);
        SessionParticipantDefinition[] roster = [new(1, 0, "Order", "Annie", Team.Order), new(2, 1, "Chaos", "Annie", Team.Chaos)];
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.Load(paths), GameData.Default, readySettleSeconds: 0.0,
            roster: roster, mapId: mapId);
        runtime.World.Clock.SetVirtual(0.0);
        runtime.Session.CreateWorld();
        for (var index = 0; index < roster.Length; index++)
        {
            TestAssert.True(runtime.Session.Authenticate(100L + index, runtime.Session.BuildKeyCheck(roster[index].PlayerId)) is not null,
                $"map {mapId} seat {index} authenticates");
            runtime.Session.Spawn(100L + index);
            TestAssert.True(runtime.Session.MarkReady(100L + index), $"map {mapId} seat {index} is ready");
        }
        runtime.Session.RunSchedulers();
        TestAssert.True(runtime.Session.Started, $"map {mapId} starts");
        runtime.Tick(Step);
        return runtime;
    }
}

using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Data;
using Amberline.Network.Replication;
using Amberline.Simulation.Items;

namespace Amberline.Tests;

/// <summary>
/// The sight of a crowded match (<see cref="VisibilityRules.ComputeRawVisibility"/>): whatever the shortcuts it takes, a team sees the units
/// <see cref="VisibilityRules.RevealsEntity"/> admits when every unit is asked with all of the team's providers, hidden units included.
/// </summary>
public static class CrowdedSightChecks
{
    [Check("network.crowded-sight-is-each-units-own-answer")]
    public static void CrowdedSight()
    {
        var grid = NavigationGrid.LoadDefault();
        var environment = new NavigationGridVisionEnvironment(grid);
        int seen = 0, unseen = 0, hidden = 0, detected = 0, single = 0;
        for (var seed = 1; seed <= 12; seed++)
        {
            var random = new Random(seed);
            var world = new WorldState();
            var units = new List<Entity>();
            for (var index = 0; index < 220; index++)
            {
                // Half of the units crowd around the middle of the map, the others stand anywhere on it.
                var crowded = index % 2 == 0;
                var at = crowded
                    ? new Position2((grid.MinX + grid.MaxX) / 2 + random.Next(-1500, 1500), (grid.MinZ + grid.MaxZ) / 2 + random.Next(-1500, 1500))
                    : new Position2(grid.MinX + random.NextDouble() * (grid.MaxX - grid.MinX), grid.MinZ + random.NextDouble() * (grid.MaxZ - grid.MinZ));
                var ward = index % 3 != 0;
                var type = ward ? UnitType.Minion : (index / 3 % 4) switch { 0 => UnitType.Hero, 1 => UnitType.Minion, 2 => UnitType.Turret, _ => UnitType.Structure };
                var unit = new Entity
                {
                    NetId = world.Allocate(type), UnitType = type, Name = "Unit" + index, Team = random.Next(5) switch { 0 => Team.Neutral, 1 or 2 => Team.Order, _ => Team.Chaos },
                    Position = at, Alive = random.Next(12) != 0, IsWard = ward, RevealsStealth = ward && random.Next(8) == 0,
                    SelectionRadius = random.Next(3) * 60.0,
                };
                if (type == UnitType.Turret) unit.Kind = EntityKind.Turret;
                else if (type == UnitType.Structure) unit.Kind = index % 2 == 0 ? EntityKind.Inhibitor : EntityKind.Nexus;
                if (random.Next(2) == 0) unit.StealthHidden = true;
                if (random.Next(20) == 0) unit.SeenByBothTeams = true;
                if (random.Next(15) == 0)
                {
                    unit.AttackRevealRemaining[(int)Team.Order] = 1.0;
                    unit.AttackRevealPosition[(int)Team.Order] = at;
                }
                world.Register(unit);
                units.Add(unit);
            }
            for (var index = 0; index < 30; index++)
            {
                var anchor = units[random.Next(units.Count)];
                var team = random.Next(2) == 0 ? Team.Order : Team.Chaos;
                world.AddTimedVisionBubble(team, anchor.Position, 50.0 + random.Next(1200), 10.0, random.Next(3) == 0,
                    random.Next(3) == 0 ? 0 : anchor.NetId, random.Next(3) == 0 ? anchor.NetId : 0);
            }

            var items = new ItemVisionService(world);
            foreach (var team in new[] { Team.Order, Team.Chaos, Team.Neutral })
            {
                var providers = VisibilityRules.BuildTeamProviders(world, team, [], side => items.Providers(side));
                bool Detects(Position2 point) => items.RevealsStealthAt(team, point);
                var raw = VisibilityRules.ComputeRawVisibility(world, team, environment, providers, Detects);
                foreach (var unit in units)
                {
                    var expected = VisibilityRules.RevealsEntity(world, team, environment, providers, Detects, unit);
                    TestAssert.Equal(expected, raw.Contains(unit.NetId), $"seed {seed}, {team}, {unit.Name}");
                    if (unit.Team == team || !unit.Alive) continue;
                    if (expected) seen++; else unseen++;
                    if (VisibilityRules.IsStealthed(unit)) { if (expected) detected++; else hidden++; }
                    if (VisibilityRules.SpecificReveal(world, team, unit) is not null) single++;
                }
            }
        }
        TestAssert.True(seen > 100 && unseen > 100 && hidden > 100 && detected > 20 && single > 20,
            $"every case is met: seen {seen}, unseen {unseen}, hidden {hidden}, detected {detected}, shown alone {single}");
    }
}

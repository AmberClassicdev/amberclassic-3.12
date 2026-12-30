using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Patch notes V1.0.0.154, "Turrets now prioritize minions in the following order", and the turret targets of the 3.12 replays.</summary>
public static class TurretOrder312Checks
{
    [Check("combat.turret-takes-super-cannon-melee-then-caster-minions-312")]
    public static void TurretMinionOrder()
    {
        using var match = new Match("Garen", foeChampion: "Sivir");
        match.Runtime.Waves!.AutomaticSpawningEnabled = false;
        var turret = match.ChaosLaneTurret;
        match.Hero.Position = new Position2(turret.Position.X - 200, turret.Position.Z);
        var minions = new List<Entity>();
        // The least wanted stands the closest.
        foreach (var (type, distance) in new[] { (MinionType.Caster, 300.0), (MinionType.Melee, 400.0), (MinionType.Siege, 500.0), (MinionType.Super, 600.0) })
        {
            var minion = match.Runtime.Waves.SpawnFixture(Team.Order, type, 0, "C", 0, 0);
            minion.Position = new Position2(turret.Position.X - distance, turret.Position.Z);
            minions.Add(minion);
        }
        for (var i = minions.Count - 1; i >= 0; i--)
        {
            TestAssert.Equal(minions[i], match.Runtime.Combat.AcquireTurretTarget(turret), $"{minions[i].MinionType} before the nearer ones");
            minions[i].Alive = false;
        }
        TestAssert.Equal(match.Hero, match.Runtime.Combat.AcquireTurretTarget(turret), "a champion comes last");
    }
}

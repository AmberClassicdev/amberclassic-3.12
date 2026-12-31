using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Sessions;

namespace Amberline.Tests.Network;

public static class ScriptedPointCampChecks
{
    // Summoner's Rift: every camp member stands on its scripted point, wakes when hit from any side and goes back there.
    [Check("neutral.312-every-rift-member-fights-back-and-goes-home")]
    public static void EveryMemberFightsBackAndGoesHome()
    {
        var roster = new[]
        {
            new SessionParticipantDefinition(1, 0, "Order", "Annie", Team.Order),
            new SessionParticipantDefinition(2, 1, "Chaos", "Annie", Team.Chaos),
        };
        using var runtime = MatchRuntime.CreateProduction(NavigationGrid.LoadDefault(), readySettleSeconds: 0.0, roster: roster);
        runtime.World.Clock.SetVirtual(0.0);
        var session = runtime.Session;
        session.CreateWorld();
        foreach (var participant in session.Participants)
        {
            var connection = checked((long)participant.PlayerId);
            TestAssert.True(session.Authenticate(connection, session.BuildKeyCheck(participant.PlayerId)) is not null);
            session.Spawn(connection);
            TestAssert.True(session.MarkReady(connection));
            participant.Hero!.HeroAutoAcquire = false;
            participant.Hero!.GodMode = true;
        }
        TestAssert.True(session.Start(), "match starts");
        runtime.Waves!.AutomaticSpawningEnabled = false;
        runtime.Combat.RestoreClock(899.9);
        runtime.Tick(0.1);

        var grid = runtime.Navigation;
        var hero = runtime.World.Entities.Values.First(unit => unit.Kind == EntityKind.Hero && unit.Team == Team.Order);
        var away = hero.Position;
        var members = runtime.World.Entities.Values.Where(unit => unit.Kind == EntityKind.Neutral && unit.Alive)
            .OrderBy(unit => unit.CampId).ThenBy(unit => unit.NeutralMember).ToArray();
        TestAssert.True(members.Length >= 20, $"the camps are up ({members.Length})");
        var failures = new List<string>();
        foreach (var monster in members)
        {
            var home = new Position2(monster.NeutralHome!.Value.X, monster.NeutralHome.Value.Z);
            var tag = FormattableString.Invariant($"camp {monster.CampId} {monster.Name}{monster.NeutralMember} ({home.X:0},{home.Z:0}{(grid.IsMovementWalkable(home) ? "" : " blocked")})");
            var sides = 0;
            for (var side = 0; side < 8; side++)
            {
                var angle = side * Math.PI / 4;
                var point = new Position2(home.X + 250 * Math.Cos(angle), home.Z + 250 * Math.Sin(angle));
                if (!grid.IsMovementWalkable(point)) continue;
                sides++;
                hero.Position = point;
                hero.AttackRange = 1000.0;
                hero.AttackCooldown = 0.0;
                if (!runtime.Combat.QueueBasicAttack(hero, monster)) { failures.Add($"{tag} side {side}: cannot be attacked"); }
                var fought = false;
                for (var step = 0; step < 30 && !fought; step++)
                {
                    runtime.Tick(0.1);
                    fought = monster.NeutralState == "engage" && monster.AttackTarget == hero.NetId;
                }
                if (!fought) failures.Add($"{tag} side {side}: no fight-back ({monster.NeutralState})");
                hero.Position = away;
                for (var step = 0; step < 200; step++) runtime.Tick(0.1);
                var gap = Math.Sqrt(Math.Pow(monster.Position.X - home.X, 2) + Math.Pow(monster.Position.Z - home.Z, 2));
                if (monster.AttackTarget is not null || gap > 75 || monster.Health < monster.MaxHealth)
                    failures.Add(FormattableString.Invariant($"{tag} side {side}: not home (state {monster.NeutralState}, gap {gap:0}, health {monster.Health:0}/{monster.MaxHealth:0})"));
            }
            Console.WriteLine($"{tag}: {sides} sides");
        }
        TestAssert.True(failures.Count == 0, string.Join("; ", failures));
    }
}

using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Data;
using Amberline.Network.Sessions;
using Amberline.Simulation;
using Amberline.Simulation.Maps;

namespace Amberline.Tests;

/// <summary>
/// A player who is not there (replays of 3.12 and near it): the champion walks to its spawn point at once, and has 1000 armor and magic resist more
/// after 60 s. Patch notes V3.7: the player who never connects too. V3.9: one lost under crowd control walks once it is free.
/// </summary>
public static class NeverConnected312Checks
{
    [Check("session.never-connected-seat-gets-the-disconnect-bonus-312")]
    public static void NeverConnectedSeat()
    {
        var roster = new[]
        {
            new SessionParticipantDefinition(1, 0, "Order", "Annie", Team.Order),
            new SessionParticipantDefinition(2, 1, "Chaos", "Annie", Team.Chaos),
        };
        GameData.ConfigureDefault(GameDataPaths.Default.ForMap(1));
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.Load(GameDataPaths.Default.ForMap(1)), GameData.Default,
            readySettleSeconds: 0.0, roster: roster, mapId: 1);
        runtime.World.Clock.SetVirtual(0.0);
        runtime.Session.AfkTrackingDisabled = true;
        runtime.Session.LoadingTimeoutSeconds = 5.0;
        runtime.Session.CreateWorld();
        TestAssert.True(runtime.Session.Authenticate(101, runtime.Session.BuildKeyCheck(1)) is not null, "the first seat authenticates");
        runtime.Session.Spawn(101);
        TestAssert.True(runtime.Session.MarkReady(101), "the first seat is ready");
        runtime.Session.RunSchedulers();
        TestAssert.True(!runtime.Session.Started, "the match waits for the second seat");
        runtime.World.Clock.SetVirtual(6.0);
        runtime.Session.RunSchedulers();
        runtime.Session.RunSchedulers();
        TestAssert.True(runtime.Session.Started, "the match starts without it after the loading limit");
        var present = runtime.Session.Participants.Single(seat => seat.PlayerId == 1).Hero!;
        var absent = runtime.Session.Participants.Single(seat => seat.PlayerId == 2).Hero!;
        runtime.Tick(1.0 / 30.0);
        var before = absent.SpellBlock;
        var armor = absent.Armor;
        for (var step = 0; step < 62 * 30; step++) runtime.Tick(1.0 / 30.0);
        TestAssert.Near(1000.0, absent.SpellBlock - before, 0.01, "magic resist of the absent player a minute later");
        TestAssert.Near(1000.0, absent.Armor - armor, 0.01, "and armor");
        TestAssert.True(Away(absent) < 60.0, $"it stands on its spawn point ({Away(absent):0})");
        TestAssert.True(present.SpellBlock < 100.0, "the player who is there gets none");
    }

    private static double Away(Entity hero)
    {
        var home = MapDefinitions.TeamSpawn(hero.Team);
        return Math.Sqrt(Math.Pow(hero.Position.X - home.X, 2) + Math.Pow(hero.Position.Z - home.Z, 2));
    }

    [Check("session.a-lost-connection-walks-home-312")]
    public static void LostConnectionWalksHome()
    {
        var roster = new[]
        {
            new SessionParticipantDefinition(1, 0, "Order", "Annie", Team.Order),
            new SessionParticipantDefinition(2, 1, "Chaos", "Annie", Team.Chaos),
        };
        GameData.ConfigureDefault(GameDataPaths.Default.ForMap(1));
        var runtime = MatchRuntime.CreateProduction(NavigationGrid.Load(GameDataPaths.Default.ForMap(1)), GameData.Default,
            readySettleSeconds: 0.0, roster: roster, mapId: 1);
        runtime.World.Clock.SetVirtual(0.0);
        runtime.Session.AfkTrackingDisabled = true;
        runtime.Session.CreateWorld();
        for (var id = 1; id <= 2; id++)
        {
            TestAssert.True(runtime.Session.Authenticate(100 + id, runtime.Session.BuildKeyCheck((ulong)id)) is not null, "authenticate");
            runtime.Session.Spawn(100 + id);
            TestAssert.True(runtime.Session.MarkReady(100 + id), "ready");
        }
        runtime.Session.RunSchedulers();
        void Run(double seconds) { for (var t = 0.0; t < seconds; t += 1.0 / 30.0) runtime.Tick(1.0 / 30.0); }
        Run(1.0);
        var lost = runtime.Session.Participants.Single(seat => seat.PlayerId == 1).Hero!;
        var other = runtime.Session.Participants.Single(seat => seat.PlayerId == 2).Hero!;
        lost.Position = new Position2(4000, 4000);
        lost.Waypoints.Clear();
        other.Position = new Position2(9000, 9000);
        Run(0.5);
        var start = Away(lost);
        TestAssert.True(start > 4000.0, "the champion stands in the lane while its player is there");
        TestAssert.True(runtime.Buffs.AddBuff(lost, "Stun", BuffType.Stun, 1.5, other.NetId, canMitigateDuration: false) is not null, "a stun");
        Run(0.1);
        runtime.Session.Disconnect(101);
        Run(1.0);
        TestAssert.Near(start, Away(lost), 1.0, "stunned, it does not move");
        Run(3.0);
        TestAssert.True(Away(lost) < start - 600.0, $"free, it walks home ({start:0} to {Away(lost):0})");
        Run(20.0);
        TestAssert.True(Away(lost) < 60.0, $"to its spawn point ({Away(lost):0})");
        TestAssert.Near(9000.0, other.Position.X, 5.0, "the other player's champion stays");
    }
}

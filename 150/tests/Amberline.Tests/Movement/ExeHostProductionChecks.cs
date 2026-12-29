using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation.Movement;

namespace Amberline.Tests;

/// <summary>
/// Batch 608: production movement through the helper (<c>MovementSystem.ExeHost.cs</c>). A helper that dies is restarted and given every
/// mirror again, with nothing lost; the third failure within a minute ends the match; without a usable EXE or helper no match starts, and
/// the refusal says why. This line's copy: host/tests keeps the older lines' checks, whose match goes on with the server's plain mover.
/// </summary>
public static class ExeHostProductionChecks
{
    // Three lane minions far apart on Summoner's Rift's mid lane (no contact), each ordered 1500 units on.
    private static readonly (Position2 Start, Position2 Goal)[] Walks =
    [
        (new Position2(3000, 3000), new Position2(4060, 4060)),
        (new Position2(6000, 6000), new Position2(7060, 7060)),
        (new Position2(9000, 9000), new Position2(10060, 10060)),
    ];

    private sealed record Scene(WorldState World, MovementSystem Movement, Entity[] Units, List<(string Level, string Event, string Text)> Log);

    private static Scene Start(GameDataPaths paths)
    {
        var world = new WorldState();
        var movement = new MovementSystem(world, NavigationGrid.Load(GameDataPaths.Default));
        var log = new List<(string, string, string)>();
        movement.StartEngine(paths, GameMaps.Normal, (level, message, properties) =>
            log.Add((level, message, string.Join(", ", properties.Select(pair => $"{pair.Key}={pair.Value}")))));
        var units = Walks.Select((walk, i) => world.Register(new Entity((uint)(0x40000100 + i), EntityKind.Minion, UnitType.Minion, Team.Order,
            walk.Start) { Speed = 325.0, Radius = 48.0, Health = 1000.0, MaxHealth = 1000.0, Alive = true })).ToArray();
        for (var i = 0; i < units.Length; i++)
            TestAssert.True(movement.SetMoveOrder(units[i].NetId, Walks[i].Goal).Count > 1, $"unit {i} is given a route");
        return new Scene(world, movement, units, log);
    }

    private static void Frame(MovementSystem movement)
    {
        movement.AdvanceSimulationTime(MovementSystem.FixedTickSeconds);
        movement.TickNonHeroes();
    }

    [Check("movement.b608-exehost-restart-resync", Serial = true, TimeoutSeconds = 300)]
    public static void HelperRestartResync()
    {
        var paths = GameDataPaths.Default;
        var steady = Start(paths);
        var crashed = Start(paths);
        try
        {
            TestAssert.Equal(MovementEngine.Helper, steady.Movement.Engine, "the helper runs (AMBERLINE_EXEHOST, the stock EXE): " +
                string.Join("; ", steady.Log.Select(line => line.Event + " " + line.Text)));
            // Frames 0-39 (every unit is still walking): a helper killed before frame 10 is restarted and resynced, and the units move as if
            // nothing had happened, bit for bit.
            for (var frame = 0; frame < 40; frame++)
            {
                if (frame == 10) crashed.Movement.KillHelperForDiagnostics();
                Frame(steady.Movement);
                Frame(crashed.Movement);
                for (var i = 0; i < Walks.Length; i++)
                    TestAssert.True(steady.Units[i].Position == crashed.Units[i].Position,
                        FormattableString.Invariant($"frame {frame} unit {i}: {steady.Units[i].Position} without a crash, {crashed.Units[i].Position} with it"));
            }
            TestAssert.Equal(MovementEngine.Helper, crashed.Movement.Engine, "one failure restarts the helper");
            TestAssert.Equal(1, crashed.Movement.HelperRestarts, "restarts");
            TestAssert.True(crashed.Log.Any(line => line.Event == "exehost.failed") && crashed.Log.Any(line => line.Event == "exehost.restarted"),
                "the failure and the restart are logged");
            // Two more failures within the minute: the match ends, and does not go on with the server's plain mover.
            crashed.Movement.KillHelperForDiagnostics();
            Frame(crashed.Movement);
            TestAssert.Equal(2, crashed.Movement.HelperRestarts, "the second failure restarts the helper too");
            crashed.Movement.KillHelperForDiagnostics();
            var ended = Fault(() => Frame(crashed.Movement), "three failures within a minute end the match");
            TestAssert.True(ended.Message.Contains("3 helper failures within a minute"), $"the fault says why: {ended.Message}");
            TestAssert.Equal(1, crashed.Log.Count(line => line is { Event: "exehost.lost", Level: "ERROR" }), "the end is logged once");
            Fault(() => Frame(crashed.Movement), "a caller that contained the fault meets it again");
        }
        finally
        {
            steady.Movement.StopEngine();
            crashed.Movement.StopEngine();
        }
    }

    [Check("movement.312-no-match-without-the-client-code", Serial = true, TimeoutSeconds = 120)]
    public static void NoMatchWithoutTheClientCode()
    {
        var root = Path.Combine(Path.GetTempPath(), "league-exehost-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(root);
        try
        {
            foreach (var (label, exeBytes, reason) in new[]
                     {
                         ("no EXE", (byte[]?)null, "missing"),
                         ("another EXE", new byte[] { 0x4d, 0x5a, 0, 0 }, "SHA-256 differs"),
                     })
            {
                var exe = Path.Combine(root, "League of Legends.exe");
                if (exeBytes is null) File.Delete(exe);
                else File.WriteAllBytes(exe, exeBytes);
                Refused(label, new GameDataPaths(root), reason);
            }
        }
        finally
        {
            try { Directory.Delete(root, recursive: true); } catch (IOException) { }
        }
    }

    [Check("movement.312-no-match-when-the-helper-dies-at-launch", Serial = true, TimeoutSeconds = 120)]
    public static void NoMatchWhenTheHelperDiesAtLaunch()
    {
        // A program that ends at once without a word stands for a helper that cannot start.
        var previous = Environment.GetEnvironmentVariable("AMBERLINE_EXEHOST");
        var dead = OperatingSystem.IsWindows() ? Path.Combine(Environment.SystemDirectory, "whoami.exe") : "/bin/false";
        Environment.SetEnvironmentVariable("AMBERLINE_EXEHOST", dead);
        try { Refused("a helper that dies", GameDataPaths.Default, "exehost"); }
        finally { Environment.SetEnvironmentVariable("AMBERLINE_EXEHOST", previous); }
    }

    [Check("movement.312-a-crowd-of-placed-units-does-not-end-the-match", Serial = true, TimeoutSeconds = 300)]
    public static void CrowdOfPlacedUnits()
    {
        var paths = GameDataPaths.Default;
        var plain = Start(paths);
        var crowded = Start(paths);
        try
        {
            TestAssert.Equal(MovementEngine.Helper, crowded.Movement.Engine, "the helper runs (AMBERLINE_EXEHOST, the stock EXE)");
            // 1000 wards at frame 5 (the old limit was 448), more than the helper holds at frame 15, gone at frame 25; all far from the walks.
            var wards = new List<Entity>();
            void Place(int count)
            {
                while (wards.Count < count)
                    wards.Add(crowded.World.Register(new Entity((uint)(0x40010000 + wards.Count), EntityKind.Ward, UnitType.Monster, Team.Order,
                        new Position2(1500 + wards.Count % 20 * 20, 9000 + wards.Count / 20 % 20 * 20)) { Speed = 0.0, Radius = 5.0, Health = 3.0, MaxHealth = 3.0, Alive = true }));
            }
            for (var frame = 0; frame < 40; frame++)
            {
                if (frame == 5) Place(1000);
                if (frame == 15) Place(MovementSystem.MaxBodies + 200);
                if (frame == 20) crowded.Movement.KillHelperForDiagnostics(); // the restart sends them all again
                if (frame == 25) foreach (var ward in wards) ward.Alive = false;
                Frame(plain.Movement);
                Frame(crowded.Movement);
                for (var i = 0; i < Walks.Length; i++)
                    TestAssert.True(plain.Units[i].Position == crowded.Units[i].Position,
                        FormattableString.Invariant($"frame {frame} unit {i}: {plain.Units[i].Position} alone, {crowded.Units[i].Position} with the wards"));
            }
            TestAssert.Equal(MovementEngine.Helper, crowded.Movement.Engine, "the match goes on");
            TestAssert.Equal(1, crowded.Movement.HelperRestarts, "restarts: the killed helper only");
            TestAssert.Equal(1, crowded.Log.Count(line => line is { Event: "exehost.left-out", Level: "WARN" }), "the units left out are logged once");
            TestAssert.Equal(0, crowded.Log.Count(line => line.Event == "exehost.lost"), "nothing is lost");
        }
        finally
        {
            plain.Movement.StopEngine();
            crowded.Movement.StopEngine();
        }
    }

    private static ExeHostException Fault(Action action, string message)
    {
        try { action(); }
        catch (ExeHostException fault) { return fault; }
        throw new InvalidOperationException(message);
    }

    private static void Refused(string label, GameDataPaths paths, string reason)
    {
        var movement = new MovementSystem(new WorldState(), NavigationGrid.Load(GameDataPaths.Default));
        var log = new List<(string Level, string Event, string Text)>();
        movement.StartEngine(paths, GameMaps.Normal, (level, message, properties) =>
            log.Add((level, message, string.Join(", ", properties.Select(pair => $"{pair.Key}={pair.Value}")))));
        var refused = Fault(movement.RequireEngine, $"{label}: the match is refused");
        TestAssert.True(refused.Message.StartsWith("The match does not start", StringComparison.Ordinal) &&
            (refused.Message.Contains(reason) || refused.Message.Contains("exehost is not installed")), $"{label}: the refusal says why ({refused.Message})");
        TestAssert.Equal(1, log.Count(line => line is { Event: "exehost.unavailable", Level: "ERROR" }), $"{label}: one log line names why");
    }
}

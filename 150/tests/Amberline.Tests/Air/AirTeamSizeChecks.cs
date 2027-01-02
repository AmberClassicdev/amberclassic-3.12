using Amberline.AirCompanion;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL (3.12 line, owner's request of 1 January 2027): custom games of up to eight a side in the AIR copy (AirTeamSizes, AirTeamViews).</summary>
public static class AirTeamSizeChecks
{
    private static readonly string[] Modules = ["man", "cs"];

    [Check("air.p312-team-size-leaves-unknown-files-alone")]
    public static void UnknownFilesAreLeft()
    {
        var root = NewRoot();
        try
        {
            TestAssert.True(AirTeamSizes.Apply(root).Contains("no ", StringComparison.Ordinal), "no file: nothing to do");
            TestAssert.True(AirTeamViews.Apply(root).Contains("no mod_man.dat", StringComparison.Ordinal), "no module: nothing to do");
            var game = Path.Combine(root, AirLobbyBots.FileName);
            Directory.CreateDirectory(Path.GetDirectoryName(game)!);
            File.WriteAllText(game, "not a flash file");
            foreach (var module in Modules)
            {
                var folder = Directory.CreateDirectory(Path.Combine(root, "mod", module)).FullName;
                File.WriteAllText(Path.Combine(folder, $"mod_{module}.dat"), "not a flash file");
                foreach (var list in new[] { "info.riotmod", "dependencies.properties" }) File.WriteAllText(Path.Combine(folder, list), $"mod/{module}/mod_{module}.dat");
            }
            var before = Contents(root);
            TestAssert.True(AirTeamSizes.Apply(root).Contains("left as it is", StringComparison.Ordinal), "an unreadable file is left");
            TestAssert.True(AirTeamViews.Apply(root).Contains("left as it is", StringComparison.Ordinal), "an unreadable module is left");
            TestAssert.Equal(before, Contents(root), "nothing is written");
        }
        finally { Directory.Delete(root, recursive: true); }
    }

    /// <summary>With AIR_CLIENT_ROOT set to a stock 3.12 client only: its files are not in the repository.</summary>
    [Check("air.p312-team-size-in-the-stock-client")]
    public static void StockClient()
    {
        var air = Environment.GetEnvironmentVariable("AIR_CLIENT_ROOT");
        if (string.IsNullOrEmpty(air) || !File.Exists(Path.Combine(air, "mod", "man", "mod_man.dat"))) return;
        var root = NewRoot();
        try
        {
            var files = Modules.SelectMany(module => new[] { $"mod_{module}.dat", "info.riotmod", "dependencies.properties" }.Select(name => Path.Combine("mod", module, name)))
                .Append(AirLobbyBots.FileName).ToArray();
            foreach (var file in files)
            {
                Directory.CreateDirectory(Path.GetDirectoryName(Path.Combine(root, file))!);
                File.Copy(Path.Combine(air, file), Path.Combine(root, file));
            }
            // After the lobby's bots, as at a start: the same file.
            AirLobbyBots.Apply(root);
            TestAssert.Equal("custom game sizes up to the server's: changed; their games: changed", AirTeamSizes.Apply(root), "the stock file changes");
            TestAssert.Equal("custom game sizes up to the server's: ready; their games: ready", AirTeamSizes.Apply(root), "a second start changes nothing");
            TestAssert.True(!AirLobbyBots.Apply(root).Contains("changed", StringComparison.Ordinal), "nor takes the bots' changes back");

            TestAssert.Equal("eight a side, lobby and end of game: changed; champion select: changed", AirTeamViews.Apply(root), "the stock modules change");
            TestAssert.Equal("eight a side, lobby and end of game: ready; champion select: ready", AirTeamViews.Apply(root), "a second start changes nothing");
            foreach (var module in Modules)
            {
                var folder = Path.Combine(root, "mod", module);
                TestAssert.True(File.ReadAllBytes(Path.Combine(air, "mod", module, $"mod_{module}.dat")).AsSpan().SequenceEqual(
                    File.ReadAllBytes(Path.Combine(folder, $"mod_{module}.dat"))), "the stock module stays: its size tells a whole AIR copy");
                foreach (var list in new[] { "info.riotmod", "dependencies.properties" })
                    TestAssert.Equal(File.ReadAllText(Path.Combine(air, "mod", module, list)).Replace($"mod_{module}.dat", $"mod_{module}8.dat", StringComparison.Ordinal),
                        File.ReadAllText(Path.Combine(folder, list)), $"{module}/{list} names the changed module, and nothing else changes");
            }
            File.WriteAllText(Path.Combine(root, "mod", "cs", "mod_cs8.dat"), "damaged");
            TestAssert.Equal("eight a side, lobby and end of game: ready; champion select: changed", AirTeamViews.Apply(root), "a damaged module is written again");
        }
        finally { Directory.Delete(root, recursive: true); }
    }

    private static string Contents(string root) => string.Join("\n", Directory.GetFiles(root, "*", SearchOption.AllDirectories).Order(StringComparer.Ordinal)
        .Select(file => Path.GetRelativePath(root, file) + "=" + File.ReadAllText(file)));

    private static string NewRoot() => Directory.CreateDirectory(Path.Combine(Path.GetTempPath(), "amber-team-size-" + Guid.NewGuid().ToString("N"))).FullName;
}

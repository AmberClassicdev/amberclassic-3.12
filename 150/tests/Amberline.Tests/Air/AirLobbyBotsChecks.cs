using Amberline.AirCompanion;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL (owner's request of 23 December 2026: bots can be added in any custom game): the add-bot button of AIR 1.70's custom lobby on
/// every map (AirLobbyBots). The Platform's side is server.air-bot-lobby-by-hand-on-every-map.</summary>
public static class AirLobbyBotsChecks
{
    [Check("air.lobby-bots-leave-an-unknown-file-alone")]
    public static void AnUnknownFileIsLeft()
    {
        var root = NewRoot();
        try
        {
            TestAssert.True(AirLobbyBots.Apply(root).Contains("no ", StringComparison.Ordinal), "no file: nothing to do");
            var path = Path.Combine(root, AirLobbyBots.FileName);
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            File.WriteAllText(path, "not a flash file");
            var before = File.ReadAllBytes(path);
            TestAssert.True(AirLobbyBots.Apply(root).Contains("left as it is", StringComparison.Ordinal), "an unreadable file is left");
            TestAssert.Equal(before, File.ReadAllBytes(path), "byte for byte");
        }
        finally { Directory.Delete(root, recursive: true); }
    }

    /// <summary>With AIR_CLIENT_ROOT set to a stock 3.12 client: the one call changes, once.</summary>
    [Check("air.lobby-bots-in-the-stock-client")]
    public static void StockClient()
    {
        var air = Environment.GetEnvironmentVariable("AIR_CLIENT_ROOT");
        if (string.IsNullOrEmpty(air) || !File.Exists(Path.Combine(air, AirLobbyBots.FileName))) return;
        var root = NewRoot();
        try
        {
            var path = Path.Combine(root, AirLobbyBots.FileName);
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            File.Copy(Path.Combine(air, AirLobbyBots.FileName), path);
            var stock = File.ReadAllBytes(path);
            TestAssert.Equal("add-bot button on every custom map: changed", AirLobbyBots.Apply(root), "the stock file changes");
            byte[] before = Inflated(stock), after = Inflated(File.ReadAllBytes(path));
            TestAssert.Equal(before.Length, after.Length, "the same length");
            TestAssert.Equal(3, before.Zip(after).Count(pair => pair.First != pair.Second), "the call alone changes (its third byte stays)");
            TestAssert.Equal("add-bot button on every custom map: ready", AirLobbyBots.Apply(root), "a second start changes nothing");
            TestAssert.False(CompanionLine.AirFiles.Any(file => file.Name.EndsWith("ClientLibGame.dat", StringComparison.OrdinalIgnoreCase)),
                "the changed file's size does not tell a whole AIR copy, or every start would copy AIR again");
        }
        finally { Directory.Delete(root, recursive: true); }
    }

    private static byte[] Inflated(byte[] swf)
    {
        using var zlib = new System.IO.Compression.ZLibStream(new MemoryStream(swf, 8, swf.Length - 8), System.IO.Compression.CompressionMode.Decompress);
        using var body = new MemoryStream();
        zlib.CopyTo(body);
        return body.ToArray();
    }

    private static string NewRoot() => Directory.CreateDirectory(Path.Combine(Path.GetTempPath(), "amber-lobby-bots-" + Guid.NewGuid().ToString("N"))).FullName;
}

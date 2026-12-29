using System.Text;
using Amberline.AirCompanion;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL: <see cref="GameFrameCap"/> turns "Stable" into "Uncapped" once, and leaves every other setting alone.</summary>
public static class GameFrameCapChecks
{
    private const string Shape = "[General]\r\nCfgVersion=3.12.258\r\nWaitForVerticalSync=1\r\nName=\u00e9\r\n\r\n[Performance]\r\nAutoPerformanceSettings={0}\r\nFrameCapType={1}\r\nShadowQuality=2\r\n";

    private static string Settings(int automatic, int cap) => string.Format(System.Globalization.CultureInfo.InvariantCulture, Shape, automatic, cap);

    [Check("air.p312-frame-cap-stable-replaced-once")]
    public static void StableReplacedOnce() => InGame((game, file) =>
    {
        TestAssert.True(GameFrameCap.Apply(game).Contains("no settings", StringComparison.Ordinal), "nothing before a first game");

        Write(file, Settings(1, 0));
        GameFrameCap.Apply(game);
        TestAssert.Equal(Settings(1, 0), Read(file), "the automatic settings still have to run");

        Write(file, Settings(0, 0));
        GameFrameCap.Apply(game);
        TestAssert.Equal(Settings(0, 2), Read(file), "only the cap changes");

        Write(file, Settings(0, 0));
        GameFrameCap.Apply(game);
        TestAssert.Equal(Settings(0, 0), Read(file), "a player who goes back to Stable keeps it");
    });

    [Check("air.p312-frame-cap-players-choice-kept")]
    public static void PlayersChoiceKept()
    {
        foreach (var cap in new[] { 1, 2, 3, 4, 5, 6, 7, 8, 9 })
            InGame((game, file) =>
            {
                Write(file, Settings(0, cap));
                GameFrameCap.Apply(game);
                TestAssert.Equal(Settings(0, cap), Read(file), $"cap {cap} is the player's");
                Write(file, Settings(0, 0));
                GameFrameCap.Apply(game);
                TestAssert.Equal(Settings(0, 0), Read(file), "Stable picked by hand later stays");
            });
    }

    private static void Write(string file, string text) => File.WriteAllText(file, text, Encoding.Latin1);
    private static string Read(string file) => File.ReadAllText(file, Encoding.Latin1);

    private static void InGame(Action<string, string> check)
    {
        var game = Path.Combine(Path.GetTempPath(), "frame-cap-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(Path.Combine(game, "DATA", "CFG"));
        try { check(game, Path.Combine(game, "DATA", "CFG", "game.cfg")); }
        finally { Directory.Delete(game, recursive: true); }
    }
}

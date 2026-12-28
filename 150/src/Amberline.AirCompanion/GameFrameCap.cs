using System.Text;
using System.Text.RegularExpressions;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's choice of 28 December 2026): the player's "Frame Rate Cap" goes once from "Stable" to "Uncapped" (the game's texts also say "Benchmark"), the value of
/// the game's own <c>DATA/CFG/defaults/Game.cfg</c> (<c>FrameCapType = 2</c>).
/// <para>Read in the 3.12.0.258 executable: at a first start the automatic graphics settings (0xaa0840) write <c>FrameCapType=0</c>, "Stable", then
/// <c>AutoPerformanceSettings=0</c>. With vertical sync off, the limiter (0xb1b8a0) then holds each frame for 1.3 times its own length plus 2 ms.
/// With vertical sync on it does so every other second: measured in a game on a 240 Hz screen, 147, 84, 147, 87, 206, 102, 160, 100 frames in successive
/// seconds at 4 to 6 ms of work a frame, and no such turns once "Uncapped" was picked.</para>
/// <para>The game makes its file during its first game, so the change is made before the second one. A note beside the file says it was done: a player
/// who goes back to "Stable" keeps it. Any other value is the player's own and stays, as does the vertical sync. Nothing here stops a start.</para>
/// </summary>
internal static partial class GameFrameCap
{
    internal const string NoteFile = "amberline-frame-cap.txt";

    /// <summary>Where the game keeps the player's file, from its own folder: Config, or DATA/CFG when it cannot write there (0xb24f30).</summary>
    private static readonly string[][] Folders = [["Config"], ["DATA", "CFG"]];

    [GeneratedRegex(@"^(?<key>[ \t]*FrameCapType[ \t]*=[ \t]*)(?<value>\d+)", RegexOptions.IgnoreCase | RegexOptions.Multiline)]
    private static partial Regex CapLine();

    [GeneratedRegex(@"^[ \t]*AutoPerformanceSettings[ \t]*=[ \t]*0[ \t]*\r?$", RegexOptions.IgnoreCase | RegexOptions.Multiline)]
    private static partial Regex AutomaticDone();

    /// <summary>Makes the change where it is due. Returns the words for the start's log.</summary>
    internal static string Apply(string gameDirectory)
    {
        var words = new List<string>();
        foreach (var folder in Folders)
        {
            var directory = Path.Combine([gameDirectory, .. folder]);
            try
            {
                if (ApplyTo(directory) is { } done) words.Add($"{string.Join('/', folder)}: {done}");
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
            { words.Add($"{string.Join('/', folder)}: not changed ({exception.GetType().Name})"); }
        }
        return "frame cap: " + (words.Count == 0 ? "no settings of a first game yet" : string.Join("; ", words));
    }

    private static string? ApplyTo(string directory)
    {
        if (!Directory.Exists(directory)) return null;
        // The game writes Game.cfg or game.cfg; under Linux the two are different names.
        var path = Directory.EnumerateFiles(directory)
            .FirstOrDefault(file => Path.GetFileName(file).Equals("Game.cfg", StringComparison.OrdinalIgnoreCase));
        if (path is null) return null;
        var note = Path.Combine(directory, NoteFile);
        if (File.Exists(note)) return "the player's (already seen to)";

        var text = File.ReadAllText(path, Encoding.Latin1);
        var cap = CapLine().Match(text);
        // Before the automatic settings have run, they would write "Stable" over the change.
        if (!cap.Success || !AutomaticDone().IsMatch(text)) return null;

        var stable = cap.Groups["value"].Value == "0";
        if (stable)
        {
            var value = cap.Groups["value"];
            var temporary = path + ".amberline-new";
            File.WriteAllText(temporary, string.Concat(text.AsSpan(0, value.Index), "2", text.AsSpan(value.Index + value.Length)), Encoding.Latin1);
            File.Move(temporary, path, overwrite: true);
        }
        File.WriteAllText(note, "The frame rate cap was looked at once; the game's own menu sets it from now on.\r\n");
        return stable ? "Stable -> Uncapped" : $"the player's ({cap.Groups["value"].Value})";
    }
}

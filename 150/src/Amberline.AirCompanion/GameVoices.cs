using System.Text;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (the 1.0.0.150 line's choice of one language for the texts and another for the voices): the game's own setting for it. Read in the
/// 3.12.0.258 executable: the voices take the game's language, then <c>[Hacks] OverrideAudioLocalization</c> when it is set (0xa55c2e), for
/// <c>LoL_Audio_&lt;locale&gt;.fev</c> and the voice banks; when that file is not there the game loads en_US's (0xaaae5c). The texts keep Locale.cfg's language.
/// <para>It is written into the defaults file (<c>DATA/CFG/defaults/Game.cfg</c>). The shipped file does not name the key, so without a language of
/// their own for the voices it is Riot's, byte for byte.</para>
/// </summary>
internal static class GameVoices
{
    internal const string Section = "[Hacks]", Key = "OverrideAudioLocalization";

    private static string PathOf(string gameDirectory) => Path.Combine(gameDirectory, "DATA", "CFG", "defaults", "Game.cfg");

    /// <summary>
    /// The languages the voices can be in: those whose game project is on the PC, and those the host has a pack for (with its size). en_AU and en_GB
    /// are left out: their projects (0.0.0.14 and 0.0.0.150) hold en_US's files, byte for byte.
    /// </summary>
    internal static IReadOnlyList<GameLanguage.Choice> Offered(string gameDirectory) => GameLanguage.All
        .Where(choice => LanguageOf(choice.Locale) == choice.Locale)
        .Select(choice => choice.Locale == GameLanguage.DefaultLocale || Installed(gameDirectory, choice.Locale) ? choice
            : LanguagePacks.Pins.TryGetValue(choice.Locale, out var pin) ? choice with { DownloadBytes = pin.Size } : null)
        .OfType<GameLanguage.Choice>()
        .ToList();

    /// <summary>Whether the language's project is on the PC, whole: a Chinese one without its AIR files is fetched again.</summary>
    private static bool Installed(string gameDirectory, string locale) => LanguagePacks.CarriesTexts(locale)
        ? LanguagePacks.AirFolder(gameDirectory, locale) is not null : GameLanguagePack.FindNewestRelease(gameDirectory, locale) is not null;

    /// <summary>The language of the voices that go with a text: its own, en_US for the two other Englishes.</summary>
    internal static string LanguageOf(string text) => text is "en_AU" or "en_GB" ? GameLanguage.DefaultLocale : text;

    /// <summary>The voices' own language the game is set to, when it is on the PC; null for the texts' language.</summary>
    internal static GameLanguage.Choice? Current(string gameDirectory, IReadOnlyList<GameLanguage.Choice> offered) =>
        Read(gameDirectory) is { } locale
            ? offered.FirstOrDefault(choice => choice.DownloadBytes == 0 && choice.Locale.Equals(locale, StringComparison.OrdinalIgnoreCase)) : null;

    /// <summary>The locale the defaults file names for the voices, else null.</summary>
    internal static string? Read(string gameDirectory)
    {
        try
        {
            var path = PathOf(gameDirectory);
            if (!File.Exists(path)) return null;
            var line = File.ReadLines(path, Encoding.Latin1).FirstOrDefault(IsKey);
            return line?[(line.IndexOf('=') + 1)..].Trim() is { Length: > 0 } value ? value : null;
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException) { return null; }
    }

    /// <summary>
    /// Sets the voices' language (<paramref name="picked"/>; null: the one of <paramref name="text"/>) before they are deployed. Voices that are not on
    /// the PC are fetched first. When the texts' own cannot be, nothing is written: the game falls back to en_US's by itself, the next window still
    /// opens on "same as the text", and its Play tries again. When a language picked by name cannot be, the start keeps <paramref name="current"/>, else
    /// the texts' own if they are there, else English, and the next window shows it. Never stops a start.
    /// </summary>
    internal static void Apply(string gameDirectory, GameLanguage.Choice text, GameLanguage.Choice? picked, GameLanguage.Choice? current, Action<string> write)
    {
        var wanted = picked ?? Offered(gameDirectory).FirstOrDefault(choice => choice.Locale == LanguageOf(text.Locale));
        if (wanted is { DownloadBytes: > 0 })
        {
            var fetched = GameLanguage.Fetch is not null && GameLanguage.Fetch(gameDirectory, wanted);
            // The texts' own voices when they are there: a start that asked for a third language keeps them.
            if (!fetched && picked is not null) picked = current ?? (GameLanguagePack.FindNewestRelease(gameDirectory, text.Locale) is not null ? null : GameLanguage.All[0]);
            write($"voices: the pack of {wanted.Locale} {(fetched ? "was downloaded" : $"could not be downloaded; {(picked is null && wanted.Locale == LanguageOf(text.Locale) ? "the game falls back to en_US's, and the next start tries again" : $"the start has the voices of {picked?.Locale ?? "the texts' language"}")}")}");
        }
        try
        {
            var written = Write(gameDirectory, picked?.Locale);
            write(written ? $"voices: {picked?.Locale ?? "the texts' language"}"
                : $"voices: the game's defaults\\Game.cfg has no {Section} section to name {picked?.Locale} in; the voices are in the texts' language");
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        { write($"voices: the game's defaults\\Game.cfg is not set to {picked?.Locale ?? "the texts' language"} ({exception.GetType().Name}); the game starts as it is"); }
    }

    /// <summary>
    /// Writes the key as the first line of the defaults file's [Hacks] section, or takes it out for null; every other byte is kept. False when a
    /// language was asked and there is no such file or section.
    /// </summary>
    internal static bool Write(string gameDirectory, string? locale)
    {
        var path = PathOf(gameDirectory);
        if (!File.Exists(path)) return locale is null;
        var text = File.ReadAllText(path, Encoding.Latin1);
        var lines = text.Split('\n').Where(line => !IsKey(line)).ToList();
        if (locale is not null)
        {
            var section = lines.FindIndex(line => line.Trim().Equals(Section, StringComparison.OrdinalIgnoreCase));
            if (section < 0) return false;
            lines.Insert(section + 1, $"{Key}={locale}{(lines[section].EndsWith('\r') ? "\r" : "")}");
        }
        var updated = string.Join('\n', lines);
        if (updated != text) File.WriteAllText(path, updated, Encoding.Latin1);
        return true;
    }

    private static bool IsKey(string line) =>
        line.IndexOf('=') is var separator and > 0 && line[..separator].Trim().Equals(Key, StringComparison.OrdinalIgnoreCase);
}

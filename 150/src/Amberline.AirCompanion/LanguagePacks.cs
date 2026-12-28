using System.IO.Compression;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (the 1.0.0.150 line's language packs, on the 3.12 line since 28 December 2026): the client bundle has the English voices alone, so one
/// language's voices (its game project, <c>projects\lol_game_client_&lt;xx_yy&gt;</c>, two files) come as their own zip from the bundle's host, pinned by
/// size and SHA-256 (<see cref="Pins"/>, in <c>LanguagePacks.Line.cs</c>), when they are picked in the start's language window and are not on the PC.
/// The two Chinese packs also bring the texts, which the bundle does not have: the game's in the project itself, AIR's in its <c>air</c> folder
/// (<see cref="DeployAir"/>).
/// The zip is fetched with the bundle's own download (<see cref="ClientBundleDownload"/>: continues where it stopped, checked before use), unpacked
/// beside the other language projects, and deleted.
/// </summary>
internal static partial class LanguagePacks
{
    /// <summary>A pack on the host: its zip's size in bytes, its SHA-256 (hex) and what it unpacks to (bytes).</summary>
    internal sealed record Pin(long Size, string Sha256, long Unpacked);

    internal static readonly Uri Host = new("https://files.amberclassic.dev/312-langues/");

    /// <summary>The packs the host has, by locale (en_US is in every install, and en_AU and en_GB have its very voice files, so they have none).</summary>
    internal static IReadOnlyDictionary<string, Pin> Pins { get; set; } = LinePins();

    internal static Uri AddressOf(string locale) => new(Host, $"langue-{locale}-312.zip");

    /// <summary>The languages whose texts are neither in the game nor in the AIR client of the bundle and come in the pack with the voices.</summary>
    internal static bool CarriesTexts(string locale) => locale is "zh_CN" or "zh_TW";

    private static string[] AirBundles(string root, string locale) =>
        [.. new[] { "App", "Game" }.Select(part => Path.Combine(root, "assets", "locale", part, $"resources-{locale}.swf"))];

    /// <summary>The AIR files the language's project on the PC brings, laid out as in the AIR client; null when it brings none.</summary>
    internal static string? AirFolder(string game, string locale)
    {
        if (!CarriesTexts(locale) || GameLanguagePack.FindNewestRelease(game, locale) is not { } release) return null;
        var folder = Path.Combine(Directory.GetParent(release)!.Parent!.FullName, "air");
        return AirBundles(folder, locale).All(File.Exists) ? folder : null;
    }

    /// <summary>
    /// Puts the AIR files the language's project brings into <paramref name="airRoot"/>, only those that are missing: a file already there is never
    /// written. The two resources bundles go last, so an interrupted copy is completed by the next start. How many were placed.
    /// </summary>
    internal static int DeployAir(string game, string airRoot, string locale)
    {
        if (AirFolder(game, locale) is not { } source) return 0;
        var last = AirBundles(source, locale);
        var placed = 0;
        foreach (var file in Directory.EnumerateFiles(source, "*", SearchOption.AllDirectories).OrderBy(file => last.Contains(file)))
        {
            var destination = Path.Combine(airRoot, Path.GetRelativePath(source, file));
            if (File.Exists(destination)) continue;
            Directory.CreateDirectory(Path.GetDirectoryName(destination)!);
            var temporary = destination + ".langpack.tmp";
            File.Copy(file, temporary, overwrite: true);
            File.Move(temporary, destination);
            placed++;
        }
        return placed;
    }

    /// <summary>Where the packs' projects go: beside the game's other language projects (the English one is always there), else as FolderMove finds them.</summary>
    internal static string? ProjectsFolder(string game)
    {
        if (FolderMove.LanguageProject(game) is { } english) return Path.GetDirectoryName(english);
        var releases = Directory.GetParent(game);
        var project = releases?.Parent;
        if (releases is not null && project?.Parent is not null && releases.Name.Equals("releases", StringComparison.OrdinalIgnoreCase) &&
            project.Name.Equals("lol_game_client", StringComparison.OrdinalIgnoreCase)) return project.Parent.FullName;
        var parent = Directory.GetParent(Path.GetFullPath(game))?.FullName;
        return parent is null ? null : Path.Combine(parent, "projects");
    }

    /// <summary>Fetches and unpacks <paramref name="locale"/>'s pack for <paramref name="game"/>; false (and nothing half-done kept) when it cannot.</summary>
    internal static async Task<bool> EnsureAsync(string game, string locale, string work, IProgress<InstallProgress>? progress, CancellationToken cancel,
        Action<string> log)
    {
        if (!Pins.TryGetValue(locale, out var pin) || ProjectsFolder(game) is not { } projects) return false;
        var address = AddressOf(locale);
        var target = Path.Combine(work, Path.GetFileName(address.AbsolutePath));
        try
        {
            using var http = ClientBundleDownload.Client();
            var source = new ClientBundleDownload.Source(address, pin.Size, pin.Sha256, pin.Unpacked, CarriesTexts(locale) ? "the language" : "the voices");
            if (!ClientBundleDownload.Room(source, target, out var why)) { log($"language pack {locale}: {why}"); return false; }
            await ClientBundleDownload.DownloadAsync(http, source, target, progress, cancel);
            progress?.Report(new($"Unpacking the {locale} {(CarriesTexts(locale) ? "texts and voices" : "voices")}…"));
            await Task.Run(() => Unpack(target, projects, cancel), cancel);
            log($"language pack {locale}: installed into {projects}");
            return true;
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or HttpRequestException or InvalidDataException or OperationCanceledException)
        {
            log($"language pack {locale}: not installed ({exception.GetType().Name}: {exception.Message})");
            return false;
        }
        finally
        {
            // The zip goes once used; a .part stays, so the next try continues it.
            try { File.Delete(target); } catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        }
    }

    /// <summary>
    /// Unpacks the zip (entries <c>projects/lol_game_client_xx_yy/releases/…</c>) into <paramref name="projects"/>: each project goes to a staging folder
    /// first and is moved into place whole, so a stop leaves no half project that would pass for a language; a path that leaves the folder is refused.
    /// </summary>
    internal static void Unpack(string zip, string projects, CancellationToken cancel)
    {
        var staging = Path.Combine(projects, ".language-staging");
        if (Directory.Exists(staging)) Directory.Delete(staging, recursive: true);
        Directory.CreateDirectory(staging);
        try
        {
            using (var archive = ZipFile.OpenRead(zip))
                foreach (var entry in archive.Entries)
                {
                    cancel.ThrowIfCancellationRequested();
                    var relative = entry.FullName.Replace('\\', '/');
                    if (!relative.StartsWith("projects/", StringComparison.Ordinal)) throw new InvalidDataException($"The language pack holds an unexpected path: {entry.FullName}");
                    relative = relative["projects/".Length..];
                    var destination = Path.GetFullPath(Path.Combine(staging, relative));
                    if (!destination.StartsWith(staging + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
                        throw new InvalidDataException($"The language pack holds a path that leaves its folder: {entry.FullName}");
                    if (relative.EndsWith('/')) { Directory.CreateDirectory(destination); continue; }
                    Directory.CreateDirectory(Path.GetDirectoryName(destination)!);
                    entry.ExtractToFile(destination, overwrite: true);
                }
            foreach (var project in Directory.EnumerateDirectories(staging))
            {
                var final = Path.Combine(projects, Path.GetFileName(project));
                if (Directory.Exists(final)) Directory.Delete(final, recursive: true);
                Directory.Move(project, final);
            }
        }
        finally { if (Directory.Exists(staging)) Directory.Delete(staging, recursive: true); }
    }

    static partial void LinePinsInto(Dictionary<string, Pin> pins);

    private static IReadOnlyDictionary<string, Pin> LinePins()
    {
        var pins = new Dictionary<string, Pin>(StringComparer.OrdinalIgnoreCase);
        LinePinsInto(pins);
        return pins;
    }
}

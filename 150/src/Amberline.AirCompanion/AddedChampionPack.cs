using System.IO.Compression;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

// Linked as source into the Platform as well (see RetailClients.cs): the host's games and its champion list read the same files as the players' clients.
#if AMBERLINE_HOST_FOLDERS
namespace Amberline.Platform.Folders;
#else
namespace Amberline.AirCompanion;
#endif

/// <summary>
/// NOT RETAIL: the files of the champion added beside the 116 of 3.12.0.258 (Karma as she was before V3.5, <c>AddedChampions</c>), which neither the
/// 3.12 game nor its AIR client has. They come as one zip from the bundle's host, pinned by size and SHA-256 and made by
/// donnees/outils/ancienne_karma_paquet.py. The zip is kept in the game folder and applied at each start, so that what a language pack or a new AIR
/// copy wrote over is put back without another download. A client without them stops at the loading screen of any game she is in, so the
/// platform offers her only when everyone in the game has them: a player tool gives
/// its <see cref="Version"/> in a header of its RTMP tunnel (<c>AddedChampionsHeader</c>).
/// <para>The zip holds <c>pack.json</c>, <c>game/…</c> and <c>air/…</c> (files under the two folders) and <c>texts/&lt;locale&gt;.json</c> (lines
/// added to the game's fontconfig_&lt;locale&gt;.txt). A file that takes the place of one of the client's names the SHA-256 of the files it may
/// replace; any other file at that path is left as it is.</para>
/// </summary>
internal static partial class AddedChampionPack
{
    internal static readonly Uri Address = new("https://files.amberclassic.dev/312/champion-ajoute-312-1.zip");
    internal const long Size = 47_149_808;
    internal const string Sha256 = "035A298182442715FF321203E3B0FEC08FAE5C77611A05E055B05DA3DAA544AE";
    internal const long Unpacked = 100_501_969;

    /// <summary>The pack's version: a pack whose files change gets the next one, with a new pin and file name.</summary>
    internal const string Version = "1";

    private const string GameMarker = "DATA/Characters/OldKarma/pack.txt", AirMarker = "assets/added-champion.txt";
    private const string AirCatalog = "assets/swfs/AirGeneratedContent.swf";

    private sealed record Entry(string Path, long Size, string Sha256, string[]? Replaces = null);
    private sealed record Content(string Version, Entry[] Game, Entry[] Air, string[] Texts);
    private static readonly JsonSerializerOptions Json = new() { PropertyNameCaseInsensitive = true };

    /// <summary>Where the zip is kept, in the game folder.</summary>
    internal static string ZipIn(string game) => Path.Combine(game, "added-champion-" + Version + ".zip");

    internal static bool Downloaded(string game) => File.Exists(ZipIn(game)) && new FileInfo(ZipIn(game)).Length == Size;

    /// <summary>Whether the last <see cref="ApplyGame"/> and <see cref="ApplyAir"/> of these folders put this version in place.</summary>
    internal static bool Installed(string game, string air) => Marked(Path.Combine(game, GameMarker)) && Marked(Path.Combine(air, AirMarker));

    private static bool Marked(string file)
    {
        try { return File.Exists(file) && File.ReadAllText(file).Trim() == Version; }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException) { return false; }
    }

    /// <summary>
    /// Puts the pack of <paramref name="game"/>'s folder into the game and into <paramref name="air"/> where something is missing. True when both
    /// can show the champion; otherwise neither marker is left standing for what failed, and <paramref name="log"/> says why.
    /// </summary>
    internal static bool Apply(string game, string air, Action<string> log)
    {
        if (!Downloaded(game)) { log("added champion: not on this PC"); return false; }
        return Apply(ZipIn(game), game, air, log);
    }

    internal static bool Apply(string file, string game, string air, Action<string> log)
    {
        try
        {
            using var zip = ZipFile.OpenRead(file);
            var pack = Read(zip);
            var inGame = ApplyGame(zip, pack, game, log);
            var inAir = ApplyAir(zip, pack, air, log);
            log($"added champion: version {Version}, {inGame} game files and {inAir} AIR files written");
            return Installed(game, air);
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or InvalidDataException or JsonException)
        {
            log($"added champion: not in place ({exception.GetType().Name}: {exception.Message})");
            return false;
        }
    }

    private static void Remove(string marker) { if (File.Exists(marker)) File.Delete(marker); }

    private static Content Read(ZipArchive zip)
    {
        using var stream = (zip.GetEntry("pack.json") ?? throw new InvalidDataException("The champion pack holds no pack.json.")).Open();
        var pack = JsonSerializer.Deserialize<Content>(stream, Json) ?? throw new InvalidDataException("The champion pack's pack.json is empty.");
        return pack.Version == Version ? pack : throw new InvalidDataException($"The champion pack is version {pack.Version}, not {Version}.");
    }

    private static int ApplyGame(ZipArchive zip, Content pack, string game, Action<string> log)
    {
        var marker = Path.Combine(game, GameMarker);
        var before = Marked(marker);
        // The marker says the whole pack is there: it goes first and comes back last.
        if (!before) Remove(marker);
        var written = Files(zip, "game/", pack.Game, game, before, log, out _);
        foreach (var locale in pack.Texts)
            if (AddTexts(zip, locale, Path.Combine(game, "DATA", "Menu", $"fontconfig_{locale}.txt"))) written++;
        if (!before) File.WriteAllText(marker, Version);
        return written;
    }

    private static int ApplyAir(ZipArchive zip, Content pack, string air, Action<string> log)
    {
        var marker = Path.Combine(air, AirMarker);
        var before = Marked(marker);
        if (!before) Remove(marker);
        var written = Files(zip, "air/", pack.Air, air, before, log, out var others);
        // Without its row in the champion table the client does not know the champion.
        if (others.Contains(AirCatalog))
        {
            Remove(marker);
            throw new InvalidDataException($"{AirCatalog} is not the 3.12 client's");
        }
        if (!before) File.WriteAllText(marker, Version);
        return written;
    }

    /// <summary>How many files were written; <paramref name="others"/>: the files left alone because they are neither the client's nor a pack's.</summary>
    private static int Files(ZipArchive zip, string prefix, Entry[] entries, string root, bool marked, Action<string> log, out List<string> others)
    {
        others = [];
        var written = 0;
        root = Path.GetFullPath(root);
        foreach (var entry in entries)
        {
            var target = Path.GetFullPath(Path.Combine(root, entry.Path));
            if (!target.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.Ordinal))
                throw new InvalidDataException($"The champion pack holds a path that leaves its folder: {entry.Path}");
            if (entry.Replaces is { } replaces)
            {
                // A language that is not on this PC.
                if (!File.Exists(target) && entry.Path != AirCatalog) continue;
                var found = File.Exists(target) ? HashOf(target) : "";
                if (found == entry.Sha256) continue;
                if (!replaces.Contains(found)) { others.Add(entry.Path); continue; }
            }
            else if (marked && File.Exists(target) && new FileInfo(target).Length == entry.Size) continue;
            Write(zip.GetEntry(prefix + entry.Path) ?? throw new InvalidDataException($"The champion pack lacks {entry.Path}."), entry, target);
            written++;
        }
        if (others.Count > 0) log($"added champion: left as they are, not the 3.12 client's files: {string.Join(", ", others)}");
        return written;
    }

    private static void Write(ZipArchiveEntry source, Entry entry, string target)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(target)!);
        var temporary = target + ".added.tmp";
        try
        {
            source.ExtractToFile(temporary, overwrite: true);
            if (HashOf(temporary) != entry.Sha256) throw new InvalidDataException($"The champion pack's {entry.Path} is damaged.");
            // The host's file share keeps a file's hash while its size and time are unchanged (HostFileShare.Build): the zip's own date would hide a change.
            File.SetLastWriteTimeUtc(temporary, DateTime.UtcNow);
            File.Move(temporary, target, overwrite: true);
        }
        finally { File.Delete(temporary); }
    }

    private static string HashOf(string file)
    {
        using var stream = File.OpenRead(file);
        return Convert.ToHexString(SHA256.HashData(stream));
    }

    /// <summary>Adds the locale's lines that <paramref name="file"/> does not have, at its end; every line that is there stays. False when nothing was missing
    /// or the language is not on this PC.</summary>
    private static bool AddTexts(ZipArchive zip, string locale, string file)
    {
        if (!File.Exists(file)) return false;
        Dictionary<string, string> lines;
        using (var stream = (zip.GetEntry($"texts/{locale}.json") ?? throw new InvalidDataException($"The champion pack lacks the {locale} texts.")).Open())
            lines = JsonSerializer.Deserialize<Dictionary<string, string>>(stream)!;
        var text = File.ReadAllText(file, Encoding.UTF8);
        var added = new StringBuilder();
        foreach (var (key, value) in lines)
            if (!text.Contains($"tr \"{key}\" =", StringComparison.Ordinal)) added.Append($"tr \"{key}\" = \"{value}\"\r\n");
        if (added.Length == 0) return false;
        // The bytes that are there stay as they are; the whole file is written beside it first, so a stop leaves no half file.
        var bytes = File.ReadAllBytes(file);
        var temporary = file + ".added.tmp";
        try
        {
            using (var output = File.Create(temporary))
            {
                output.Write(bytes);
                if (bytes is not [.., (byte)'\n']) output.Write("\r\n"u8);
                output.Write(Encoding.UTF8.GetBytes(added.ToString()));
            }
            File.Move(temporary, file, overwrite: true);
        }
        finally { File.Delete(temporary); }
        return true;
    }

    /// <summary>Puts a checked zip into the game folder whole; an earlier version's zip goes.</summary>
    internal static void Keep(string zip, string game)
    {
        var temporary = ZipIn(game) + ".tmp";
        try
        {
            File.Copy(zip, temporary, overwrite: true);
            File.Move(temporary, ZipIn(game), overwrite: true);
        }
        finally { File.Delete(temporary); }
        foreach (var older in Directory.EnumerateFiles(game, "added-champion-*.zip").Where(file => !Path.GetFullPath(file).Equals(Path.GetFullPath(ZipIn(game)))).ToArray())
            File.Delete(older);
    }
}

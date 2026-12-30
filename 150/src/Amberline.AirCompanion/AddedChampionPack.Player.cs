namespace Amberline.AirCompanion;

/// <summary>The player tool's part of <see cref="AddedChampionPack"/>: the download and the start's step.</summary>
internal static partial class AddedChampionPack
{
    /// <summary>The player's download window (<see cref="PlayerInstallWindow.FetchAddedChampion"/>), set for the starts a person opens; null elsewhere.</summary>
    internal static Func<string, bool>? Fetch { get; set; }

    /// <summary>
    /// A start, before AIR opens: fetches the pack when the game folder has none, and applies it. A failure or a Cancel is logged and the start goes
    /// on without the champion; the next start asks again. True when this PC can show her.
    /// </summary>
    internal static bool Prepare(string game, string air, Action<string>? write = null)
    {
        write ??= Console.WriteLine;
        if (!Downloaded(game) && Fetch is not null && !Fetch(game)) write("added champion: not downloaded; the next start asks again");
        return Apply(game, air, write);
    }

    /// <summary>Fetches the zip into <paramref name="game"/>; false (and nothing half-done kept there) when it cannot.</summary>
    internal static async Task<bool> EnsureAsync(string game, string work, IProgress<InstallProgress>? progress, CancellationToken cancel, Action<string> log)
    {
        var source = new ClientBundleDownload.Source(Address, Size, Sha256, Unpacked + Size, "the added champion");
        var target = Path.Combine(work, Path.GetFileName(source.Address.AbsolutePath));
        try
        {
            using var http = ClientBundleDownload.Client();
            if (!ClientBundleDownload.Room(source, target, out var why)) { log($"champion pack: {why}"); return false; }
            await ClientBundleDownload.DownloadAsync(http, source, target, progress, cancel);
            await Task.Run(() => Keep(target, game), cancel);
            log($"champion pack: in {game}");
            return true;
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or HttpRequestException or InvalidDataException or OperationCanceledException)
        {
            log($"champion pack: not downloaded ({exception.GetType().Name}: {exception.Message})");
            return false;
        }
        finally
        {
            // A .part stays, so the next try continues it.
            try { File.Delete(target); } catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        }
    }
}

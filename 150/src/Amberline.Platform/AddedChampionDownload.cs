using System.Security.Cryptography;
using Amberline.Platform.Folders;

namespace Amberline.Platform;

/// <summary>
/// NOT RETAIL: the host's side of the added champion's files (<see cref="AddedChampionPack"/>). The game servers read her data from the host's game
/// folder and the champion list comes from the host's AIR folder, so when the Platform starts without them it fetches the same pinned zip as
/// the players and applies it to both. Without them she is simply not offered (<c>AddedChampions.Served</c>).
/// </summary>
public static class AddedChampionDownload
{
    /// <summary>True when the host can offer her afterwards; false with <paramref name="log"/> saying why.</summary>
    public static async Task<bool> EnsureAsync(string game, string air, Action<string> log, CancellationToken cancel = default)
    {
        // The champion is added to a whole 3.12 client only.
        if (!Directory.Exists(Path.Combine(game, "DATA", "Characters", "Karma")) || !File.Exists(Path.Combine(air, "assets", "swfs", "AirGeneratedContent.swf")))
            return false;
        if (!AddedChampionPack.Downloaded(game))
        {
            var work = Path.Combine(Path.GetTempPath(), "amberline-champion-" + Guid.NewGuid().ToString("N"));
            try
            {
                Directory.CreateDirectory(work);
                var zip = Path.Combine(work, "champion.zip");
                log($"The added champion's files are not in {game}; downloading them from {AddedChampionPack.Address.Host}.");
                using var time = CancellationTokenSource.CreateLinkedTokenSource(cancel);
                time.CancelAfter(TimeSpan.FromMinutes(10));
                using (var http = new HttpClient(new SocketsHttpHandler { ConnectTimeout = TimeSpan.FromSeconds(15) }) { Timeout = Timeout.InfiniteTimeSpan })
                {
                    await using var input = await http.GetStreamAsync(AddedChampionPack.Address, time.Token);
                    await using var output = File.Create(zip);
                    await input.CopyToAsync(output, time.Token);
                }
                string actual;
                await using (var stream = File.OpenRead(zip)) actual = Convert.ToHexString(await SHA256.HashDataAsync(stream, time.Token));
                if (actual != AddedChampionPack.Sha256) throw new InvalidDataException("The downloaded champion does not match its SHA-256.");
                AddedChampionPack.Keep(zip, game);
            }
            catch (Exception error) when (error is IOException or UnauthorizedAccessException or HttpRequestException or InvalidDataException or OperationCanceledException)
            {
                log($"The added champion could not be downloaded, so games do not offer her: {error.Message}");
                return false;
            }
            finally { try { Directory.Delete(work, true); } catch (Exception e) when (e is IOException or UnauthorizedAccessException) { } }
        }
        return AddedChampionPack.Apply(game, air, log);
    }
}

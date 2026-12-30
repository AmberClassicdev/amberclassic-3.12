using System.Security.Cryptography;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (owner, 30 December 2026): on Linux the AIR client and the game draw through DXVK instead of Wine's own Direct3D 9 (WineD3D). The
/// AIR client's WineD3D (OpenGL) output flickered and went black while its window moved (KDE Plasma on Wayland, NVIDIA); the game on DXVK was the
/// owner's own setup since 28 December 2026, and the owner chose it for every Linux player too. The Linux player script (player/linux.sh)
/// keeps the 32-bit <c>d3d9.dll</c> of the official DXVK 3.2.1 archive and names it in <see cref="Variable"/>; before each start this class puts
/// that file beside <c>LolClient.exe</c> and beside <c>League of Legends.exe</c> (Wine's <c>d3d9=n,b</c> then loads it). Windows never sets the
/// variable, so nothing changes there. <c>off</c> (the script's KIT_DXVK_D3D9=0) takes our file away again. A <c>d3d9.dll</c> that is not this
/// DXVK file is never replaced or deleted (<see cref="GameDxvk"/> still takes off the 2.7.1 file of the 1.0.0.150 line's builds). Never stops a start.
/// </summary>
internal static class LinuxDxvk
{
    /// <summary>Set by the Linux player script only: <c>off</c>, or the Windows path of the DXVK file it checked.</summary>
    internal const string Variable = "AMBERLINE_DXVK_D3D9";

    /// <summary>Size and SHA-256 of <c>x32/d3d9.dll</c> in dxvk-3.2.1.tar.gz (github.com/doitsujin/dxvk, release v3.2.1).</summary>
    internal const long OurSize = 8_101_888;
    internal const string OurSha256 = "A55B3977BE2D0772ACDECAB9C8DD77737CA796482CC9153EBD98E4A915BCFA99";

    internal const string DllName = "d3d9.dll";

    /// <summary>Places or removes the file in <paramref name="folder"/> as <paramref name="setting"/> says. Returns the words for the start's log.</summary>
    internal static string Apply(string folder, string? setting) => Apply(folder, setting, OurSize, OurSha256);

    /// <summary><see cref="Apply(string, string?)"/> with the file's size and SHA-256 given (the checks use a file of their own).</summary>
    internal static string Apply(string folder, string? setting, long size, string sha256)
    {
        try { return Decide(folder, setting, size, sha256); }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        { return "nothing changed this start (" + exception.Message + ")"; }
    }

    private static string Decide(string folder, string? setting, long size, string sha256)
    {
        bool IsOurs(string path) => Matches(path, size, sha256);
        var target = Path.Combine(folder, DllName);
        if (string.IsNullOrEmpty(setting)) return "not asked";
        if (string.Equals(setting, "off", StringComparison.OrdinalIgnoreCase))
        {
            if (!File.Exists(target)) return "off";
            if (!IsOurs(target)) return "off (a d3d9.dll that is not DXVK 3.2.1 stays)";
            File.Delete(target);
            return "off (DXVK's d3d9.dll deleted)";
        }
        if (!IsOurs(setting)) return "the script's file is missing or does not pass its check; nothing changed";
        if (File.Exists(target)) return IsOurs(target) ? "in place" : "a d3d9.dll that is not DXVK 3.2.1 stays";
        var part = target + ".part";
        File.Copy(setting, part, overwrite: true);
        if (!IsOurs(part))
        {
            File.Delete(part);
            return "the copy did not pass its check; nothing changed";
        }
        File.Move(part, target);
        return "placed";
    }

    internal static bool IsOurs(string path) => Matches(path, OurSize, OurSha256);

    private static bool Matches(string path, long size, string sha256)
    {
        if (!File.Exists(path) || new FileInfo(path).Length != size) return false;
        using var stream = File.OpenRead(path);
        return string.Equals(Convert.ToHexString(SHA256.HashData(stream)), sha256, StringComparison.OrdinalIgnoreCase);
    }
}

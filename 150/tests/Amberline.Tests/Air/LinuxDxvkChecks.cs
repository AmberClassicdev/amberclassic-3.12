using System.Security.Cryptography;
using Amberline.AirCompanion;

namespace Amberline.Tests.Air;

/// <summary>NOT RETAIL: <see cref="LinuxDxvk.Apply(string, string?)"/> puts the Linux script's DXVK file beside LolClient.exe and the game, takes only that file
/// away again, and never touches another d3d9.dll.</summary>
public static class LinuxDxvkChecks
{
    [Check("air.p312-linux-dxvk-placed-only-from-the-checked-file")]
    public static void PlacedOnlyFromTheCheckedFile()
    {
        var root = Directory.CreateTempSubdirectory("air-dxvk-").FullName;
        try
        {
            var air = Directory.CreateDirectory(Path.Combine(root, "air")).FullName;
            var source = Path.Combine(root, "dxvk.dll");
            File.WriteAllText(source, "stand-in for DXVK's d3d9.dll");
            var size = new FileInfo(source).Length;
            var sha = Convert.ToHexString(SHA256.HashData(File.ReadAllBytes(source)));
            var target = Path.Combine(air, LinuxDxvk.DllName);

            TestAssert.Equal("not asked", LinuxDxvk.Apply(air, null, size, sha), "Windows and older scripts set nothing");
            TestAssert.Equal("not asked", LinuxDxvk.Apply(air, "", size, sha), "an empty setting is nothing");
            TestAssert.True(!File.Exists(target), "nothing placed when not asked");

            TestAssert.True(LinuxDxvk.Apply(air, Path.Combine(root, "missing.dll"), size, sha).Contains("nothing changed", StringComparison.Ordinal),
                "a missing source changes nothing");
            File.WriteAllText(Path.Combine(root, "other.dll"), "another file");
            LinuxDxvk.Apply(air, Path.Combine(root, "other.dll"), size, sha);
            TestAssert.True(!File.Exists(target), "a source that fails its check is not copied");

            TestAssert.Equal("placed", LinuxDxvk.Apply(air, source, size, sha), "placed");
            TestAssert.Equal(File.ReadAllText(source), File.ReadAllText(target), "the same bytes");
            TestAssert.True(!File.Exists(target + ".part"), "no part file left");
            TestAssert.Equal("in place", LinuxDxvk.Apply(air, source, size, sha), "a second start keeps it");

            TestAssert.Equal("off (DXVK's d3d9.dll deleted)", LinuxDxvk.Apply(air, "off", size, sha), "off takes our file away");
            TestAssert.True(!File.Exists(target), "deleted");
            TestAssert.Equal("off", LinuxDxvk.Apply(air, "OFF", size, sha), "off with nothing there");
        }
        finally { Directory.Delete(root, recursive: true); }
    }

    [Check("air.p312-linux-dxvk-never-touches-another-d3d9")]
    public static void NeverTouchesAnotherD3d9()
    {
        var root = Directory.CreateTempSubdirectory("air-dxvk-").FullName;
        try
        {
            var air = Directory.CreateDirectory(Path.Combine(root, "air")).FullName;
            var source = Path.Combine(root, "dxvk.dll");
            File.WriteAllText(source, "stand-in for DXVK's d3d9.dll");
            var size = new FileInfo(source).Length;
            var sha = Convert.ToHexString(SHA256.HashData(File.ReadAllBytes(source)));
            var target = Path.Combine(air, LinuxDxvk.DllName);
            File.WriteAllText(target, "the player's own wrapper");

            TestAssert.Equal("a d3d9.dll that is not DXVK 3.2.1 stays", LinuxDxvk.Apply(air, source, size, sha), "not replaced");
            TestAssert.Equal("off (a d3d9.dll that is not DXVK 3.2.1 stays)", LinuxDxvk.Apply(air, "off", size, sha), "not deleted");
            TestAssert.Equal("the player's own wrapper", File.ReadAllText(target), "unchanged");
            TestAssert.True(LinuxDxvk.Apply(Path.Combine(root, "no-such-folder"), source, size, sha).StartsWith("nothing changed this start", StringComparison.Ordinal),
                "an error never stops a start");
            TestAssert.True(!LinuxDxvk.IsOurs(source), "the real pin is DXVK 3.2.1's file, not the stand-in");
        }
        finally { Directory.Delete(root, recursive: true); }
    }
}

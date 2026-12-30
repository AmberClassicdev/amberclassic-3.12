// Portraits and backgrounds, read from a client that the 3.12 player (or the 150 window) installed on this machine. Without one, names are shown.
using Avalonia;
using Avalonia.Controls;
using Avalonia.Layout;
using Avalonia.Media;
using Avalonia.Media.Imaging;

namespace DuelsRobots;

public static class Pictures
{
    private static readonly Dictionary<string, Bitmap?> Loaded = new();
    private static readonly Dictionary<string, string> Files = new(StringComparer.OrdinalIgnoreCase);
    private static string _assets = "";

    /// <summary>Looks for the pictures; run away from the window, a player's folder being large.</summary>
    public static void Find()
    {
        var data = Environment.GetEnvironmentVariable("XDG_DATA_HOME") is { Length: > 0 } set ? set
            : Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".local", "share");
        foreach (var place in new[] { Path.Combine(data, "amberline-312", "prefix", "drive_c"), Path.Combine(data, "parties-robots-jeu", "client"), Path.Combine(data, "amberline-150", "prefix", "drive_c") })
        {
            if (Air(place, 7) is not { } air) continue;
            foreach (var file in Directory.EnumerateFiles(Path.Combine(air, "assets", "images", "champions"))) Files[Path.GetFileName(file)] = file;
            _assets = Path.Combine(air, "assets");
            return;
        }
    }

    private static string? Air(string folder, int depth)
    {
        if (Directory.Exists(Path.Combine(folder, "air", "assets", "images", "champions"))) return Path.Combine(folder, "air");
        if (depth == 0 || !Directory.Exists(folder)) return null;
        try
        {
            foreach (var inside in new DirectoryInfo(folder).EnumerateDirectories())
                // A Wine folder may point back at the whole disk.
                if (inside.LinkTarget is null && !inside.Name.Equals("windows", StringComparison.OrdinalIgnoreCase) && Air(inside.FullName, depth - 1) is { } found) return found;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        return null;
    }

    private static Bitmap? Load(string? file, int width)
    {
        if (file is null) return null;
        if (Loaded.TryGetValue(file, out var known)) return known;
        Bitmap? bitmap = null;
        try
        {
            if (File.Exists(file)) { using var stream = File.OpenRead(file); bitmap = Bitmap.DecodeToWidth(stream, width); }
        }
        catch (Exception) { }   // a picture that cannot be read is a picture that is not there
        return Loaded[file] = bitmap;
    }

    public static Bitmap? Splash(string name) => Load(Files.GetValueOrDefault(name + "_Splash_0.jpg"), 1215);
    public static Bitmap? Backdrop() => _assets.Length == 0 ? null : Load(Path.Combine(_assets, "storeImages", "layout", "home_bg.jpg"), 1266);

    public static Control Portrait(string name, double size, IBrush edge)
    {
        Control inside = Load(Files.GetValueOrDefault(name + "_Square_0.png"), 120) is { } picture
            ? new Image { Source = picture, Stretch = Stretch.UniformToFill }
            : new TextBlock { Text = name[..Math.Min(3, name.Length)], FontSize = size * 0.36, Foreground = Ui.Soft, HorizontalAlignment = HorizontalAlignment.Center, VerticalAlignment = VerticalAlignment.Center };
        RenderOptions.SetBitmapInterpolationMode(inside, BitmapInterpolationMode.HighQuality);
        var frame = new Border { Width = size, Height = size, Background = Ui.Dark, BorderBrush = edge, BorderThickness = new Thickness(1), Child = inside };
        ToolTip.SetTip(frame, name);
        return frame;
    }
}

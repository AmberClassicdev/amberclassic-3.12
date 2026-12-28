namespace Amberline.Platform;

/// <summary>
/// One banner of the store home: the item it unlocks, the blue line over the title, the title's lines with their size in pixels, the lines of
/// the text, and where the item's splash stands (left, top and width in pixels, measured against the recording).
/// </summary>
internal sealed record StoreBanner(string ItemId, string Kicker, IReadOnlyList<(string Text, int Size)> Title, IReadOnlyList<string> Body,
    (int Left, int Top, int Width) Splash);

/// <summary>
/// The store home's content of this line. The copy that compiles is the seam, like <see cref="AirLine"/>: the shared store code reads these
/// values and holds none of its own. 3.12 line: read off the recording of the store home taken in the first week of patch 3.12
/// (https://www.youtube.com/watch?v=feH87hRilzU). It shows three of the four banners: Championship Thresh, the week's champion sale
/// (<see cref="PlatformStoreCatalog.ActiveSales"/> gives it) and Creator Viktor. The fourth is not known and is left out.
/// </summary>
internal static class StoreLine
{
    public static readonly IReadOnlyList<StoreBanner> Banners =
    [
        new("skin:412002", "NEW SKIN", [("CHAMPIONSHIP", 51), ("THRESH", 65)],
            ["For a limited time, celebrate the", "epic battles of Season 3 with the", "new Championship Thresh skin!"], (46, -5, 728)),
        new("skin:112003", "NEW SKIN", [("CREATOR", 64), ("VIKTOR", 64)],
            ["Creator Viktor leads the march of", "machines with no intention of being left", "behind. Join the evolution!"], (97, -19, 677)),
    ];

    /// <summary>What's New, left to right.</summary>
    public static readonly IReadOnlyList<string> NewItemIds = ["champion:222", "skin:222001", "skin:112003", "skin:412002"];

    /// <summary>The two Featured Item panels: Forecast Janna and Pool Party Renekton.</summary>
    public static readonly IReadOnlyList<string> FeaturedItemIds = ["skin:40005", "skin:58006"];

    /// <summary>Top Sellers: Spirit Guard Udyr, Lucian, Hired Gun Lucian, Arcade Hecarim, Aatrox.</summary>
    public static readonly IReadOnlyList<string> TopSellerIds = ["skin:77003", "champion:236", "skin:236001", "skin:120004", "champion:266"];
}

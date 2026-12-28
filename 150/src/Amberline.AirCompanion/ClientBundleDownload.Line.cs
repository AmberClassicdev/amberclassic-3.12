// The 3.12 line's client bundle for the setup window's download (the shared part is ClientBundleDownload.cs).
namespace Amberline.AirCompanion;

internal static partial class ClientBundleDownload
{
    /// <summary>
    /// The 3.12 client bundle: 56,566 entries, 5,718,808,211 bytes unpacked (read from the zip's own directory, 28 December 2026): the game with its
    /// en_US voices, the AIR client 0.0.1.53 and the server scripts; no 2011 launcher. When the file there differs from the pin, setup takes the
    /// files the player's host shares (PlayerDownload).
    /// </summary>
    static partial void LineSource(ref Source? source) => source = new(
        new Uri("https://files.amberclassic.dev/312/patch-3.12-client-bundle.zip"),
        3_071_812_166,
        "A1046FC9A8D29714B944DC9E6E259353C7F3180AF0C433AE7B25F75F4B53FB0D",
        5_718_808_211);
}

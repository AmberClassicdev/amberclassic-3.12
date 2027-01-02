using System.IO.Compression;
using System.Security.Cryptography;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's choice of 1 January 2027): above 1920x1200 the game's windows keep the share of the screen they have at 1080p.
/// <para>Read in the 3.12.0.258 executable: 0x99d9a0 sizes the windows after <c>HudResolutionDefaults.ini</c> and holds their scale to 1, the scoreboard's is
/// fixed, the options' is <c>FoundryOptionsHeight</c> (0.9 when game.cfg has none), the shop's movie stops at 0.95 and the minimap's icons stay within
/// <c>minimap_fenrir.ini</c>'s minScale and maxScale. In 4K they were all half the size of the rest (seen in the real client).</para>
/// <para>In the copy <see cref="GameAddressSpace"/> starts, those limits are multiplied by height / 1080 when the screen is higher than 1200 lines, and by 1
/// at any other size. The bars above the units, with their names and levels, are drawn by other code:
    /// theirs grow about the unit's point on the screen.</para>
/// <para>The shop's movie is a changed copy of the game's own file, beside it, that only the changed executable reads.</para>
/// </summary>
internal static class GameInterfaceScale
{
    private const string StockShop = "FoundryItemShop.gfx";
    /// <summary>As long as <see cref="StockShop"/>, whose place it takes in the executable (which names it .swf).</summary>
    internal const string ShopName = "AmberlineItemUi.gfx";
    private const string StockShopSha256 = "DD8F8355155487A9F4338F45AFB552E749C94D17980E2C8AA24563093A4F332C";

    /// <summary>File offsets, in the 3.12.0.258 executable, and the bytes put there.</summary>
    internal static readonly (int Offset, byte[] Bytes)[] Changes =
    [
        // From 0xef78b0, after the frame limits' wait. Addresses are relative to the code: the executable may be loaded anywhere.
        (0xAF6CB0, Convert.FromHexString(
            // xmm0 = height > 1200 ? height / 1080 : 1
            "50E800000000588B8036E468008B80347302003DB00400007F05B838040000F30F2AC06800008744F30F5E04245858C3" +
            // 0xef78e0: a window's scale goes up to xmm0 instead of 1
            "E8CBFFFFFF0F2FC80F868863AAFF0F28C8E98063AAFFCCCC" +
            // 0xef78f8: a fixed scale is multiplied by it; the scoreboard, which its movie places 438 and 300 from its middle and foot, moves with its size
            "DDD8E8B1FFFFFFF30F59C88B4424108038530F856663AAFF682C010000DB042468B6010000DB0424F30F110424D9E8D82C24DCC9DECADA2BDB1BDA6B04DB5B0483C408E93663AAFF" +
            // 0xef7940: the options' scale
            "FF742404E87769C2FF83C404E85FFFFFFF50F30F110424D80C2458C3" +
            // 0xef795c and 0xef7978: the minimap icons' two limits, for its two callers
            "E84FFFFFFFF30F105638F30F59D0F30F106634F30F59E0E98500AEFF" +
            "50F30F110424E82DFFFFFFF30F105138F30F59D0F30F105934F30F59D8F30F1004248D642404E9E93AAEFF")),
        (0x59D06A, Convert.FromHexString("E9719C5500E9849C5500EBF9")), // 0x99dc6a, the limit to 1 and the fixed scale
        (0x5F78AA, Convert.FromHexString("E891F44F00")),               // 0x9f84aa, the options
        (0x5D6DF3, Convert.FromHexString("E964FF51009090909090")),     // 0x9d79f3, the minimap's icons
        (0x5DA882, Convert.FromHexString("E9F1C451009090909090")),     // 0x9db482
        (0xC09860, "AmberlineItemUi.swf"u8.ToArray()),                 // the shop's file
        // The bars, names and levels above the units. 0xa05f60 draws them one unit at a time: while it does, the factor and the unit's point are kept after
        // .data's last value (0x2ea2840, zero the rest of the time), and the two functions that draw a rectangle and a text read them there.
        (0x2C8, [0x00, 0x99, 0xD2, 0x01]),                             // .data's size, with those twelve bytes
        (0x6053B3, Convert.FromHexString("E9EB194F00")),               // 0xa05fb3, the call to the unit's bar
        (0xAF6DA3, Convert.FromHexString(
            "50E807FFFFFF660F7EC281FA0000803F741EE800000000580586AEFA0189108B54240C518B0A8948048B4A048948085958FF5004E800000000580564AEFA01832000" +
            "5F5EE9CCE5B0FF")),
        (0x73C93D, Convert.FromHexString("E91849390090")),             // 0xb3d53d, a rectangle: its corner and its size
        (0xAD125A, Convert.FromHexString(
            "F30F104C240CE8000000005805DB09FD0183380074218D542444E88D0E98FFF30F104208F30F59C2F30F114208F30F59520CF30F11520CE9ADB6C6FF")),
        (0x7447B5, Convert.FromHexString("E9B824F1FF")),               // 0xb453b5, a text: its point and its scale
        (0x656C72, Convert.FromHexString("E8000000005805C9AF4402833800740E8D542414E87BB4DFFFE9B32F2D0083EC145657E920DB0E00")),
        // 0xd2a843: the game sets a text above its point by the height of its line before the scale, so the rest of that height is taken off here
        (0x929C43, Convert.FromHexString(
            "8B0089422889422C837A240375238B4104F30F2A4004F30F2A4808F30F58C1F30F59D0F30F584204F30F5CC2F30F11420483EC145657E93CABE1FF")),
        // 0xb451a9, 0x853103: the game does not scale the space between two words, which it counts scaled in the text's width. Done for the texts scaled here
        (0x7445A9, Convert.FromHexString("E855DFD0FF90909090")),
        (0x452503, Convert.FromHexString("F30F2A4810E8A3476A000F2E433C7504F30F59C8F30F58D1C3")),
        // 0x852d06: point = unit's point + (point - unit's point) * factor
        (0x452106, Convert.FromHexString("F30F1010F30F1002F30F5C4004F30F59C2F30F584004F30F1102F30F104204F30F5C4008F30F59C2F30F584008F30F114204C3")),
    ];

    /// <summary>
    /// In the movie's ItemShopModule.SetViewport, in the place of its own lines: scale = height > 1200 ? height / 1137 : 0.95 (1137 is 1080 / 0.95), then the
    /// least of it and of what the screen's width and height leave, rounded up to a hundredth as before.
    /// </summary>
    private const int ShopOffset = 69_900;
    private static readonly byte[] ShopBytes = Convert.FromHexString(
        "5D036603756307D325B0090E080000D325F108A37563075D8A01668A015D8A01668A01620562066207468B01032464A2468C01012464A3756307" +
        "020202020202020202020202020202020202");

    /// <summary>Writes the shop the changed executable reads. False when the game's own file is not there: that executable would then have no shop.</summary>
    internal static bool WriteShop(string gameDirectory)
    {
        var folder = Path.Combine(gameDirectory, "DATA", "Menu_SC4");
        var stock = Path.Combine(folder, StockShop);
        if (!File.Exists(stock)) return false;
        var shop = Shop(File.ReadAllBytes(stock));
        var path = Path.Combine(folder, ShopName);
        if (File.Exists(path) && File.ReadAllBytes(path).AsSpan().SequenceEqual(shop)) return true;
        var temporary = path + ".amberline-new";
        File.WriteAllBytes(temporary, shop);
        File.Move(temporary, path, overwrite: true);
        return true;
    }

    /// <summary>The game's shop with that scale, no longer compressed. As it is when it is not the file known here.</summary>
    internal static byte[] Shop(byte[] stock)
    {
        if (Convert.ToHexString(SHA256.HashData(stock)) != StockShopSha256) return stock;
        using var shop = new MemoryStream();
        shop.Write("GFX"u8);
        shop.Write(stock, 3, 5);
        using (var movie = new ZLibStream(new MemoryStream(stock, 8, stock.Length - 8), CompressionMode.Decompress)) movie.CopyTo(shop);
        var changed = shop.ToArray();
        ShopBytes.CopyTo(changed, 8 + ShopOffset);
        return changed;
    }
}

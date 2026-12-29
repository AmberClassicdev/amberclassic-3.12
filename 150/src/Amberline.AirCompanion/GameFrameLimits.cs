using System.Text;
using System.Text.RegularExpressions;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's request of 29 December 2026): the game's "Frame Rate Cap" also offers 120, 144 and 240 FPS, and holds the rate it names.
/// <para>Read in the 3.12.0.258 executable: 0xb1bc60 turns <c>FrameCapType</c> into the limiter's four numbers (times the work, plus, shortest frame,
/// longest frame) and knows 0 to 6 only (25, 30, 60 and 80 FPS are 3 to 6). Its menu shows two, 5 ("60 FPS") and 2 ("Uncapped"). In the copy
/// <see cref="GameAddressSpace"/> starts, the blocks of 3, 4 and 6, which no menu offers, answer to 7, 8 and 9 with 120, 144 and 240 FPS: the shortest
/// frame alone counts, as for "Uncapped". The stock executable, if it has to be started, takes 7 to 9 as its own 1, "at most 240 FPS".</para>
/// <para>The limiter (0xb1b8a0) also missed its own rate: once a second it lifted the cap when the mean frame was longer, and it waited by
/// <c>Sleep(5)</c>. Its own code, run with 4 ms of work a frame at "60 FPS", gave 70, 51, 70, 51 frames in successive seconds; it now gives 60. The cap
/// is never lifted, and the wait is <c>Sleep(1)</c> while more than 2 ms remain, then <c>Sleep(0)</c>.</para>
/// <para>The menu is a changed copy of the game's own file, beside it, that only the changed executable reads.</para>
/// </summary>
internal static partial class GameFrameLimits
{
    private const string StockMenu = "FoundryOptionsMenu.xml";
    /// <summary>As long as <see cref="StockMenu"/>, whose place it takes in the executable.</summary>
    internal const string MenuName = "AmberlineOptionsUi.xml";
    private const string StockLine = "<option label=\"flash_optionsMenu_option_stable\"      value=\"5\" />";

    /// <summary>File offsets, in the 3.12.0.258 executable, and the bytes put there.</summary>
    internal static readonly (int Offset, byte[] Bytes)[] Changes =
    [
        (0x278, [0x00, 0x6A]),                            // .text's size, up to the end of its place in the file, for the wait below
        (0x71AD38, [0xEB]),                               // 0xb1b938, jae -> jmp: the cap is not lifted
        (0x71ADB3, Convert.FromHexString("E8C8BE3D000F1F4000")), // 0xb1b9b3, push 5; call Sleep; call the clock -> call the wait
        // 0xef7880, the wait: Sleep(remaining > 0.002 ? 1 : 0), then the clock. Addresses are relative to it: the executable may be loaded anywhere.
        (0xAF6C80, Convert.FromHexString("E80000000058F30F104C2410F30F5C889F0B2D000F2F88270000000F97C00FB6C050FFD6E927BEBBFF9090906F12033B")),
        .. Limit(0x71B0E0, plus: 0x71B0E9, shortest: 0x71B0F3, longest: 0x71B0FD, times: 0x71B107, type: 7, framesPerSecond: 120),
        .. Limit(0x71B10E, plus: 0x71B117, shortest: 0x71B121, longest: 0x71B12B, times: 0x71B135, type: 8, framesPerSecond: 144),
        .. Limit(0x71B16A, plus: 0x71B173, shortest: 0x71B17D, longest: 0x71B187, times: 0x71B191, type: 9, framesPerSecond: 240),
        (0xC1216C, Encoding.ASCII.GetBytes(MenuName)),    // the menu's file
    ];

    private static (int, byte[])[] Limit(int compared, int plus, int shortest, int longest, int times, byte type, int framesPerSecond) =>
    [
        (compared, [type]),
        (plus, BitConverter.GetBytes(0.000001f)),
        (shortest, BitConverter.GetBytes(1f / framesPerSecond)),
        (longest, BitConverter.GetBytes(0.05f)),
        (times, BitConverter.GetBytes(0.5f)),
    ];

    /// <summary>Writes the menu the changed executable reads. False when the game's own file is not there: that executable would then have no menu.</summary>
    internal static bool WriteMenu(string gameDirectory)
    {
        var folder = Path.Combine(gameDirectory, "DATA", "Menu_SC4");
        var stock = Path.Combine(folder, StockMenu);
        if (!File.Exists(stock)) return false;
        var menu = Menu(File.ReadAllText(stock, Encoding.Latin1));
        var path = Path.Combine(folder, MenuName);
        if (File.Exists(path) && File.ReadAllText(path, Encoding.Latin1) == menu) return true;
        var temporary = path + ".amberline-new";
        File.WriteAllText(temporary, menu, Encoding.Latin1);
        File.Move(temporary, path, overwrite: true);
        return true;
    }

    [GeneratedRegex(@"[ \t]*<dropdown ini=""\[Performance\]FrameCapType"".*?</dropdown>\r?\n", RegexOptions.Singleline)]
    private static partial Regex CapList();

    [GeneratedRegex(@"[ \t]*<checkbox ini=""\[Performance\]EnableFXAA""")]
    private static partial Regex FirstOfItsGroup();

    /// <summary>
    /// The game's menu with the three limits after its "60 FPS", and that list first of its group: from its own place, its five lines went below a
    /// 1024x768 screen (seen in the real client). As it is when it is not the menu known here.
    /// </summary>
    internal static string Menu(string stock)
    {
        var list = CapList().Match(stock);
        if (!list.Success || !list.Value.Contains(StockLine, StringComparison.Ordinal)) return stock;
        var rest = stock.Remove(list.Index, list.Length);
        var first = FirstOfItsGroup().Match(rest);
        if (!first.Success) return stock;
        var limits = new[] { (Type: 7, Rate: 120), (Type: 8, Rate: 144), (Type: 9, Rate: 240) }
            .Select(limit => $"\r\n            <option label=\"{limit.Rate} FPS\" value=\"{limit.Type}\" />");
        return rest.Insert(first.Index, list.Value.Replace(StockLine, StockLine + string.Concat(limits), StringComparison.Ordinal));
    }
}

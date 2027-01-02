using System.Globalization;
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's request of 1 January 2027): the game shows up to eight champions a side, for the custom games the server allows.
/// <para>Read in the 3.12.0.258 executable: the players' table of the loading screen has twelve places (0x14838f8, 181 bytes each, other data right
/// after it), a side has six, the allies' portraits six (an object of 0x17c bytes, whose end a seventh ally is written past) with elements for four,
/// and the scoreboard's movie five rows a side.</para>
/// <para>In the copy <see cref="GameAddressSpace"/> starts, the table moves to a section of its own with sixteen places, the portraits' object has rows
/// of seven, and the scoreboard of eight rows is taken when the server sent the places past the twelfth, which it does when a side has more than five
/// players (LoadingPackets.ExtraPlayers). Any other game is as it was: same packets, same scoreboard, and portraits past the allies stay hidden.</para>
/// <para>The scoreboard and the interface's lists are changed copies of the game's own files, beside them, that only the changed executable reads.</para>
/// </summary>
internal static partial class GameTeamSize
{
    private const string StockScoreboard = "Scoreboard.gfx", StockScenes = "Scenes.ini", StockFrames = "TeamFrames.ini", StockSettings = "FastHUD.ini";
    private const string StockScoreboardSha256 = "F3EEA1391CC3E87D5C5F315BE6B0D349C843F19EBC2EC2EDE1B646AE12162F00";
    internal const string ScoreboardName = "AmberlineTeam8.gfx";
    internal const string FramesName = "AmberlineTeamFrames.ini";
    /// <summary>Each as long as the game's own, whose place it takes in the executable.</summary>
    internal const string ScenesName = "Amber8.ini", SettingsName = "Amber8H.ini";
    internal static readonly (string Stock, string Name)[] Lists =
        [("ElementsListNormal.ini", "AmberlineLstNormal.ini"), ("ElementsListFlipped.ini", "AmberlineLstFlipped.ini")];

    /// <summary>File offsets, in the 3.12.0.258 executable, and the bytes put there.</summary>
    internal static readonly (int Offset, byte[] Bytes)[] Changes =
    [
        // A seventh section, ".team", at 0x3010000: sixteen places of 181 bytes, zeroes when the game starts.
        (0x17E, Convert.FromHexString("0700")),
        (0x1C8, Convert.FromHexString("0010C102")),
        (0x360, Convert.FromHexString("2E7465616D000000500B00000000C1020000000000000000000000000000000000000000800000C0")),
        // The loading screen's table: its readers and its writer go to the new place, whose end is four places further.
        .. Table(
            "5C2B18:57000103 5C3008:A70B0103 5C3464:00000103 5C3478:500B0103 5C348F:00000103 5C349D:08000103 5C34A6:0A000103 " +
            "5C34F8:0E000103 5C3E27:13000103 5C3E53:630B0103 5C47CD:00000103 5C47D3:97000103 5C481E:13090103"),
        (0x44FD87, Convert.FromHexString("751CF68418E8F6FFFF800F84924A1700058208000089442410E93B4A1700E8000000005981C13D027C0239CB0F8C274A1700E96B4A1700")), // 0x850987, after the twelfth player: the four that follow the packet, when its flag says so
        (0x5C125F, Convert.FromHexString("08")), // 0x9c1e5f, a side has eight places at most, not six
        (0x5C1285, Convert.FromHexString("08")), // 0x9c1e85
        (0x5C4824, Convert.FromHexString("E95EB5E8FF5F5E5D5B59C3")), // 0x9c5424, the way to the first
        (0x65B3CB, Convert.FromHexString("E9D85F4600909090909090")), // 0xa5bfcb, the way to the second
        (0xAC13A8, Convert.FromHexString("E8000000005E81C602E114026A0C5FF64305800F8415A0B9FF6A105FE90DA0B9FF")), // 0xec1fa8, the icons' loop: twelve places or sixteen
        // The allies' portraits: each row of the object (0x40 to 0x17c) has seven places, so the object has 0x1b0 bytes, and the loops go to seven.
        .. Table(
            "59904A:07 599106:B0000000 59915C:94000000 5992EC:94000000 59934C:94010000 59935B:58010000 599373:58010000 59938F:3C010000 " +
            "5993CB:94010000 5993D5:94010000 5993E4:58010000 599427:B0000000 5994E1:20010000 599512:04010000 599531:20010000 " +
            "599562:04010000 599591:20010000 59963F:CC000000 59966E:E8000000 59974C:5C 59976C:78 599778:C8 59979A:00010000 5997C3:07 " +
            "5997CE:74010000 599823:78 599828:07 599832:C8 5998E7:E4 599942:1C 59999D:38 5999F8:54 599A53:70 599AAE:8C000000 " +
            "599B6A:E0000000 599BC8:C4000000 599C26:00010000 599C91:74010000 599E20:E8000000 599E25:07 599FC3:78 599FDA:C8 59A007:E4 " +
            "59A01E:1C 59A035:38 59A04C:54 59A063:70 59A07A:8C000000 59A0AE:E0000000 59A0C8:C4000000 59A0E3:00010000 59A0E9:1C010000 " +
            "59A0F6:07 59A114:74010000 59A199:E8000000 59A1A5:07 5ABE8B:B0010000"),
        (0x5ACAD4, Convert.FromHexString("E828130800")), // 0x9ad6d4, the scoreboard's movie
        (0x62DE01, Convert.FromHexString("E8000000005A83BA761E5E02007408814424048575EBFFE9734AF5FF")), // 0xa2ea01: the other name when the thirteenth place of the players' table holds anything (an empty place holds -1)
        (0xAC13C9, Convert.FromHexString("416D6265726C696E655465616D382E73776600")), // 0xec1fc9, that name
        // The interface's lists, which the settings name when a game starts and the executable when the minimap changes sides.
        (0xC36600 + 14, Encoding.ASCII.GetBytes(SettingsName)),
        (0xC0F638, Encoding.ASCII.GetBytes(Lists[1].Name)),
        (0xC0F650, Encoding.ASCII.GetBytes(Lists[0].Name)),
        (0xC3661C, Encoding.ASCII.GetBytes(ScenesName)),
    ];

    private static IEnumerable<(int, byte[])> Table(string changes) =>
        changes.Split(' ').Select(change => change.Split(':')).Select(change => (Convert.ToInt32(change[0], 16), Convert.FromHexString(change[1])));

    /// <summary>Writes the files the changed executable reads. False when one of the game's own is not there: that executable would then lack a part of its interface.</summary>
    internal static bool WriteInterface(string gameDirectory)
    {
        var movies = Path.Combine(gameDirectory, "DATA", "Menu_SC4");
        var hud = Path.Combine(gameDirectory, "DATA", "Menu", "HUD", "Hud2012");
        var elements = Path.Combine(hud, "Elements");
        var settings = Path.Combine(gameDirectory, "DATA", "Menu", "HUD", "defaults");
        if (!new[] { Path.Combine(movies, StockScoreboard), Path.Combine(hud, StockScenes), Path.Combine(elements, StockFrames) }
                .Append(Path.Combine(settings, StockSettings)).Concat(Lists.Select(list => Path.Combine(hud, list.Stock))).All(File.Exists)) return false;
        Write(Path.Combine(movies, ScoreboardName), Scoreboard(File.ReadAllBytes(Path.Combine(movies, StockScoreboard))));
        WriteText(Path.Combine(hud, StockScenes), Path.Combine(hud, ScenesName), Scenes);
        WriteText(Path.Combine(elements, StockFrames), Path.Combine(elements, FramesName), Frames);
        foreach (var (stock, name) in Lists)
            WriteText(Path.Combine(hud, stock), Path.Combine(hud, name), list => list.Replace(StockFrames, FramesName, StringComparison.Ordinal));
        WriteText(Path.Combine(settings, StockSettings), Path.Combine(settings, SettingsName),
            text => Lists.Aggregate(text, (names, list) => names.Replace("=" + list.Stock, "=" + list.Name, StringComparison.Ordinal)));
        return true;
    }

    private static void WriteText(string stock, string path, Func<string, string> change) =>
        Write(path, Encoding.Latin1.GetBytes(change(File.ReadAllText(stock, Encoding.Latin1))));

    private static void Write(string path, byte[] bytes)
    {
        if (File.Exists(path) && File.ReadAllBytes(path).AsSpan().SequenceEqual(bytes)) return;
        var temporary = path + ".amberline-new";
        File.WriteAllBytes(temporary, bytes);
        File.Move(temporary, path, overwrite: true);
    }

    // The movie's team of five rows, 49 apart, and the same with eight, 32.5 apart, from 15 above.
    private const int TeamOffset = 5_498, TeamLength = 175;
    private static readonly byte[] Team = Convert.FromHexString(
        "FF090C0100003A000100BF061A0000002601003900142855806D63506C6179657253756D6D6172793000BF061A000000265C003900142826C06D63506C6179657253756D6D61" +
        "72793100BF061A00000026B700390016141E006D63506C6179657253756D6D6172793200BF061A0000002612013900180A0C946D63506C6179657253756D6D6172793300BF06" +
        "1B000000266D0139001A05046A006D63506C6179657253756D6D6172793400BF061B00000026C80139001A0505AF006D63506C6179657253756D6D6172793500BF061B000000" +
        "26230239001A0506F4006D63506C6179657253756D6D6172793600BF061B000000267E0239001C02820E406D63506C6179657253756D6D617279370040000000");

    // The ground of a row, 32 high instead of 36 (each of the two kinds of row has two grounds), and MAX_PLAYERS_ON_TEAM.
    private static readonly (int Offset, byte Value)[] MovieChanges =
    [
        (2_655, 52), (2_656, 131), (2_659, 80), (2_690, 32), (2_694, 20), (4_793, 52), (4_794, 131), (4_797, 80), (4_828, 32), (4_832, 20), (33_900, 8),
    ];

    /// <summary>The game's scoreboard with eight rows a side, no longer compressed. As it is when it is not the file known here.</summary>
    internal static byte[] Scoreboard(byte[] stock)
    {
        if (Convert.ToHexString(SHA256.HashData(stock)) != StockScoreboardSha256) return stock;
        using var movie = new MemoryStream();
        movie.Write(stock, 0, 8);
        using (var packed = new ZLibStream(new MemoryStream(stock, 8, stock.Length - 8), CompressionMode.Decompress)) packed.CopyTo(movie);
        var changed = movie.ToArray();
        foreach (var (offset, value) in MovieChanges) changed[offset] = value;
        changed = [.. changed[..TeamOffset], .. Team, .. changed[(TeamOffset + TeamLength)..]];
        "GFX"u8.CopyTo(changed);
        BitConverter.TryWriteBytes(changed.AsSpan(4), changed.Length);
        return changed;
    }

    [GeneratedRegex(@"^/{10,}\r?\n", RegexOptions.Multiline)]
    private static partial Regex Separator();

    [GeneratedRegex(@"^Name: (?:Team\w*?)3(?=(?:Realtime)?\r?$)", RegexOptions.Multiline)]
    private static partial Regex FourthAlly();

    [GeneratedRegex(@"^(Name: Team\w*?|Group: Team|Texture: TeamImage)3(?=(?:Realtime)?\r?$)", RegexOptions.Multiline)]
    private static partial Regex FourthAllyWords();

    [GeneratedRegex(@"^(Rect: [-\d.]+,)([-\d.]+)( - [-\d.]+,)([-\d.]+)(?= /)", RegexOptions.Multiline)]
    private static partial Regex Rectangle();

    /// <summary>The game's scenes, with the fifth to seventh allies' after the fourth's.</summary>
    internal static string Scenes(string stock) => WithAllies(stock, 0);

    /// <summary>The game's allies' portraits, with the fifth to the seventh below the fourth, as far apart as the others.</summary>
    internal static string Frames(string stock) => WithAllies(stock, 58.88);

    private static string WithAllies(string stock, double step)
    {
        var changed = new StringBuilder(stock.Length * 2);
        var starts = Separator().Matches(stock).Select(line => line.Index).Append(stock.Length).ToArray();
        changed.Append(stock, 0, starts[0]);
        for (var index = 0; index + 1 < starts.Length; index++)
        {
            var block = stock[starts[index]..starts[index + 1]];
            changed.Append(block);
            if (!FourthAlly().IsMatch(block)) continue;
            if (!block.EndsWith('\n')) changed.Append("\r\n");
            for (var ally = 4; ally < 7; ally++)
            {
                var down = step * (ally - 3);
                string Lower(string number) => (double.Parse(number, CultureInfo.InvariantCulture) + down).ToString("0.00", CultureInfo.InvariantCulture);
                changed.Append(Rectangle().Replace(FourthAllyWords().Replace(block, "${1}" + ally),
                    place => place.Groups[1].Value + Lower(place.Groups[2].Value) + place.Groups[3].Value + Lower(place.Groups[4].Value)));
            }
        }
        return changed.ToString();
    }
}

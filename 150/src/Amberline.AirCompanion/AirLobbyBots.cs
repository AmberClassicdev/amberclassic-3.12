namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (owner's request of 28 December 2026 on the 3.12 line: bots on every map). The 3.12 AIR client shows a custom lobby's owner the
/// "Add Bot" button when GameMap.canAddBotsToMap says so: maps 1, 2, 6, 8 and 10, so not the Howling Abyss (12).
/// The Platform takes a bot on every map it offers (PlatformGames.AddBot). So before each start the player tool changes, in the AIR copy, the one
/// caller of that method, TeamSelectionController.computeCanAddBotsToGame in lib/ClientLibGame.dat: a lobby with a map, seen by its owner, takes bots.
/// The four bytes of the call are replaced by four others, so the method's jumps stay right. GameMap itself is in lib/ClientLibDomain.dat, whose size
/// tells a whole AIR copy (<see cref="CompanionLine.AirFiles"/>): that file is not touched. A file that is already changed, or whose method is not
/// 3.12's byte for byte, is left as it is. It never stops a start.
/// <para>
/// The same file fills the difficulty menu of a bot's row (TeamSelectionController.initialize) with one entry, bot_difficulty_easy ("Beginner"). NOT
/// RETAIL (owner, the same day: the difficulty chosen in that menu): the client's own two further texts follow it, bot_difficulty_medium
/// ("Intermediate") and bot_difficulty_hard ("Advanced"), translated in every language. The menu sends the entry's place as botSkillLevel, so
/// 0, 1 and 2, the order of the bots' rune and mastery files (eNEWBIE, eINTERMEDIATE, eADVANCED).
/// </para>
/// <para>
/// "Add Bot" (TeamSelectionController.addDefaultBotToGame) sends SKILL_LEVEL_BASIC, 0. NOT RETAIL (owner, 29 December 2026): it sends 1, so a new bot
/// is Intermediate. The Platform cannot do it: a Beginner chosen in the menu reaches it as the same 0.
/// </para>
/// </summary>
public static class AirLobbyBots
{
    internal static readonly string FileName = Path.Combine("lib", "ClientLibGame.dat");
    private const string MethodName = "canAddBotsToMap";

    /// <summary>return (masterGameController.gameMap &amp;&amp; isOwner) ? masterGameController.gameMap.canAddBotsToMap() : false, as 3.12 compiled it.</summary>
    private static readonly byte[] Stock = Convert.FromHexString("D030D0663C66487612160000D0664A762A76120B000029D0663C664846A9020076482748");
    private const int CallAt = 28;
    /// <summary>In place of callproperty canAddBotsToMap(0), which takes the map off the stack and leaves its answer: pop, pushtrue, nop, nop.</summary>
    private static readonly byte[] Always = [0x29, 0x26, 0x02, 0x02];

    private const string EasyName = "bot_difficulty_easy";
    private static readonly string[] HarderNames = ["bot_difficulty_medium", "bot_difficulty_hard"];

    /// <summary>if (availableBotDifficulties == null) { names = []; names.push(getString("resources", "bot_difficulty_easy")); ... }, as 3.12 compiled it.</summary>
    private static readonly byte[] StockMenu = Convert.FromHexString(
        "D030208032D5D05D3366334634002C472C484635026136D0663720142400005D324A32008032D5"
        + "D15D3366334634002C472C4D46380246390129D05D0CD14A0C01613747");
    /// <summary>In <see cref="StockMenu"/>: the 24-bit length its test jumps over, and the call that adds the one name, from getlocal1 to pop.</summary>
    private const int MenuSkipAt = 28, PushAt = 39, PushNameAt = 50, PushEnd = 58;

    private const string DefaultName = "addDefaultBotToGame";

    /// <summary>addDefaultBotToGame as 3.12 compiled it: a random champion's BotParticipant, with botSkillLevel = BotParticipant.SKILL_LEVEL_BASIC.</summary>
    private static readonly byte[] StockDefault = Convert.FromHexString(
        "D0302080C50163042080056305D0D261A801D02661AB01D0D146FF0101808002D7D320142E00005DC501204AC5010180C501630462045DD20166D20166810261D401D0620446"
        + "CA010129D02646C9010129103300005D05D36682024A05018005630562055D05660566830261840262055D626662D14685020146D50100618602D0620546C601012947");
    private const int LevelAt = 100;
    /// <summary>In place of BotParticipant.SKILL_LEVEL_BASIC (findpropstrict, getproperty, getproperty): pushbyte 1, then nops.</summary>
    private static readonly byte[] Intermediate = [0x24, 0x01, 0x02, 0x02, 0x02, 0x02, 0x02];

    public static string Apply(string airRoot)
    {
        var path = Path.Combine(airRoot, FileName);
        string button = "no " + FileName, menu = button, level = button;
        try
        {
            if (File.Exists(path))
            {
                var stock = File.ReadAllBytes(path);
                (var file, button) = WithBotsOnEveryMap(stock);
                (var second, menu) = WithEveryDifficulty(file ?? stock);
                (var third, level) = WithIntermediateFirst(second ?? file ?? stock);
                if ((third ?? second ?? file) is { } changed)
                {
                    var temporary = path + ".amber";
                    File.WriteAllBytes(temporary, changed);
                    File.Move(temporary, path, overwrite: true);
                }
            }
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or InvalidDataException or IndexOutOfRangeException
                                              or ArgumentException or OverflowException) { button = menu = level = "left as it is (" + exception.Message + ")"; }
        return "add-bot button on every custom map: " + button + "; bot difficulty menu: " + menu + "; new bots intermediate: " + level;
    }

    internal static (byte[]? File, string State) WithBotsOnEveryMap(byte[] swf) => WithInPlace(swf, MethodName, Stock, CallAt, Always);

    internal static (byte[]? File, string State) WithIntermediateFirst(byte[] swf) => WithInPlace(swf, DefaultName, StockDefault, LevelAt, Intermediate);

    /// <summary>The method that is <paramref name="stock"/>, with <paramref name="put"/> over as many bytes at <paramref name="at"/>: its jumps stay right.</summary>
    internal static (byte[]? File, string State) WithInPlace(byte[] swf, string name, byte[] stock, int at, byte[] put)
    {
        if (SwfAbc.Holding(swf, name) is not { } abc) return (null, "left as it is (not the 3.12 file)");
        byte[] changed = [.. stock[..at], .. put, .. stock[(at + put.Length)..]];
        if (Find(abc, changed).Length == 1) return (null, "ready");
        if (Find(abc, stock) is not [var body]) return (null, "left as it is (not the 3.12 method)");
        var file = abc.With([], body, body.CodeStart + at, put.Length, put, stack: 0);
        return SwfAbc.Holding(file, name) is { } after && Find(after, changed).Length == 1 && Find(after, stock).Length == 0
            ? (file, "changed") : throw new InvalidDataException("the rewritten file does not read back");
    }

    internal static (byte[]? File, string State) WithEveryDifficulty(byte[] swf)
    {
        if (SwfAbc.Holding(swf, EasyName) is not { } abc) return (null, "left as it is (not the 3.12 file)");
        if (HarderNames.All(name => abc.IndexOf(name) >= 0))
            return (null, Find(abc, Menu(abc.IndexOf(HarderNames[0]), abc.IndexOf(HarderNames[1]))).Length == 1 ? "ready" : "left as it is (not the 3.12 method)");
        if (HarderNames.Any(name => abc.IndexOf(name) >= 0) || Find(abc, StockMenu) is not [var body])
            return (null, "left as it is (not the 3.12 method)");
        var wanted = Menu(abc.Strings.Count, abc.Strings.Count + 1);
        // From the test's length to the end of the one call: the rest of the method stays.
        var file = abc.With(HarderNames, body, body.CodeStart + MenuSkipAt, PushEnd - MenuSkipAt,
            wanted[MenuSkipAt..(wanted.Length - (StockMenu.Length - PushEnd))], stack: 0);
        return SwfAbc.Holding(file, EasyName) is { } after && Find(after, wanted).Length == 1 && Find(after, StockMenu).Length == 0
            ? (file, "changed") : throw new InvalidDataException("the rewritten file does not read back");
    }

    /// <summary><see cref="StockMenu"/> with the call repeated for the two names, given by their places in the string pool.</summary>
    private static byte[] Menu(int medium, int hard)
    {
        byte[] Push(int name) => [.. StockMenu[PushAt..PushNameAt], .. SwfAbc.U30(name), .. StockMenu[(PushNameAt + 1)..PushEnd]];
        byte[] more = [.. Push(medium), .. Push(hard)];
        var skip = StockMenu[MenuSkipAt] + more.Length;
        return [.. StockMenu[..MenuSkipAt], (byte)skip, (byte)(skip >> 8), (byte)(skip >> 16), .. StockMenu[(MenuSkipAt + 3)..PushEnd], .. more, .. StockMenu[PushEnd..]];
    }

    internal static SwfAbc.Body[] Find(SwfAbc abc, byte[] code) =>
        abc.Bodies.Where(body => !body.Exceptions && abc.Abc[body.CodeStart..body.CodeEnd].SequenceEqual(code)).ToArray();
}

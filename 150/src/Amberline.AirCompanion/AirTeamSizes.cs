namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's request of 1 January 2027): the custom game window offers up to eight players a side on every map.
/// <para>In 3.12's AIR client, CreatePracticeGameController (lib/ClientLibGame.dat) lists the sizes up to the smaller of maxPracticeGameSize, which the
/// server sends (AirDtos), and half of the map's totalPlayers, ten or six; the window then takes the last one. In the AIR copy the sizes above the map's
/// are added once the window has taken its own, so it still opens on five, or three on Twisted Treeline. canCreateGame compares the game's places with
/// the map's too: that comparison becomes "true", as many bytes, so the method's jumps stay right.</para>
/// <para>A file that is already changed, or whose methods are not 3.12's byte for byte, is left as it is. It never stops a start.</para>
/// </summary>
public static class AirTeamSizes
{
    private const string SizesName = "updateTeamSizes", CreateName = "canCreateGame";

    /// <summary>updateTeamSizes as 3.12 compiled it. The size is in its second register, where the loop leaves the first one that is too large.</summary>
    private static readonly byte[] StockSizes = Convert.FromHexString(
        "D0302400D65600805DD5D0662066302013460000240173D6101B000009D22402A25D0966096604663B0F060000D1D2465E0129D2C073D6D25D0966096604663AAE762A76120E0000"
        + "29D2D06620663066392F01A2AE7611C2FFFFD0665FD16160D066154629002947");
    private const string AddItem = "addItem", Like = "getItemAt";

    /// <summary>canCreateGame as 3.12 compiled it, and where "game.maxNumPlayers &lt;= game.gameMap.totalPlayers" is.</summary>
    private static readonly byte[] StockCreate = Convert.FromHexString(
        "D030D06620662820AB96762A7612130000295D366636D06620662846370166382403B0762A76120A000029D06620663020AB96762A76120A000029D06620662D2400AF762A76120F"
        + "000029D06620662DD0662066306639AE762A761213000029D06620662D5D0966096604663A2402A2AE762A761210000029D06620662D5D0966096604663BB07648");
    private const int CreateAt = 75;

    public static string Apply(string airRoot)
    {
        var path = Path.Combine(airRoot, AirLobbyBots.FileName);
        string sizes = "no " + AirLobbyBots.FileName, create = sizes;
        try
        {
            if (File.Exists(path))
            {
                var stock = File.ReadAllBytes(path);
                (var file, sizes) = WithEverySize(stock);
                (var second, create) = WithEveryGame(file ?? stock);
                if ((second ?? file) is { } changed)
                {
                    var temporary = path + ".amber";
                    File.WriteAllBytes(temporary, changed);
                    File.Move(temporary, path, overwrite: true);
                }
            }
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or InvalidDataException or IndexOutOfRangeException
                                              or ArgumentException or OverflowException) { sizes = create = "left as it is (" + exception.Message + ")"; }
        return "custom game sizes up to the server's: " + sizes + "; their games: " + create;
    }

    internal static (byte[]? File, string State) WithEverySize(byte[] swf)
    {
        if (SwfAbc.Holding(swf, SizesName) is not { } abc) return (null, "left as it is (not the 3.12 file)");
        if (abc.NameOf(AddItem) is > 0 and var ready && AirLobbyBots.Find(abc, Sizes(ready)).Length == 1) return (null, "ready");
        if (abc.IndexOf(AddItem) >= 0 || abc.NameOf(Like) is not (> 0 and var like) || AirLobbyBots.Find(abc, StockSizes) is not [var body])
            return (null, "left as it is (not the 3.12 method)");
        var wanted = Sizes(abc.Names);
        var file = abc.With([AddItem], body, body.CodeEnd - 1, 1, wanted[(StockSizes.Length - 1)..], stack: 0, like);
        return SwfAbc.Holding(file, SizesName) is { } after && after.NameOf(AddItem) == abc.Names && AirLobbyBots.Find(after, wanted).Length == 1
            ? (file, "changed") : throw new InvalidDataException("the rewritten file does not read back");
    }

    /// <summary><see cref="StockSizes"/>, then: if (game.gameMap) while (size &lt;= ClientConfig.instance.maxPracticeGameSize) teamSizes.addItem(size++).</summary>
    private static byte[] Sizes(int addItem)
    {
        // label, getlocal0, getproperty teamSizes, getlocal2, callpropvoid addItem(1), then size + 1 as the method's own loop does it.
        byte[] add = [0x09, 0xD0, 0x66, 0x5F, 0xD2, 0x4F, .. SwfAbc.U30(addItem), 0x01, 0xD2, 0xC0, 0x73, 0xD6];
        // size <= maxPracticeGameSize, read as above; ifle goes back to the label.
        byte[] test = [0xD2, 0x5D, 0x09, 0x66, 0x09, 0x66, 0x04, 0x66, 0x3A, 0x16];
        return [.. StockSizes[..^1], 0xD0, 0x66, 0x20, 0x66, 0x30, 0x12, .. Jump(4 + add.Length + test.Length + 3), 0x10, .. Jump(add.Length),
            .. add, .. test, .. Jump(-(add.Length + test.Length + 3)), 0x47];
    }

    private static byte[] Jump(int distance) => [(byte)distance, (byte)(distance >> 8), (byte)(distance >> 16)];

    internal static (byte[]? File, string State) WithEveryGame(byte[] swf) => AirLobbyBots.WithInPlace(swf, CreateName, StockCreate, CreateAt, True(13));

    /// <summary>pushtrue, then nops.</summary>
    private static byte[] True(int length) => [0x26, .. Enumerable.Repeat((byte)0x02, length - 1)];
}

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's request of 1 January 2027: custom games of up to eight a side, <see cref="AirTeamSizes"/>). Three screens of 3.12's AIR
/// client have room for five players a side. In the AIR copy they show eight:
/// <list type="bullet">
/// <item>the custom lobby (TeamPanel2, mod/man/mod_man.dat): the list of a team scrolls once it has more rows than the panel shows;</item>
/// <item>champion select (ChampionSelectPlayerList.updatePlayers, mod/cs/mod_cs.dat): the cards past the fifth are made when a team needs them, and
/// all of that team's cards are then drawn at 16/25 of their size, 61 pixels apart instead of 100;</item>
/// <item>the end of game's overview (EndOfGameScoreboard.show, mod/man/mod_man.dat): up to eight rows a side, one team right after the other, in a list
/// that scrolls. The two teams' side colors and the line between them are at fixed places, so they are hidden then.</item>
/// </list>
/// Up to five a side the code does what Riot's does. The end of game's Grid and Graph pages are not changed: they show the first five of each team.
/// <para>The sizes of the two stock files tell a whole AIR copy (<see cref="CompanionLine.AirFiles"/>), so they stay: the changed ones are written beside
/// them, and the module's info.riotmod and dependencies.properties name those. A file whose methods are not 3.12's byte for byte is left. It never stops a
/// start.</para>
/// </summary>
public static class AirTeamViews
{
    /// <summary>One method: Riot's code, ours, and how much deeper ours takes the stack.</summary>
    private sealed record Change(byte[] Stock, byte[] Ours, int Stack);

    private sealed record Module(string Folder, string File, string Changed, string Holding, Change[] Changes);

    /// <summary>The properties of TeamPanel2's list, from its row height of 70: horizontalScrollPolicy then verticalScrollPolicy, "off"; ours has "auto" for the second.</summary>
    private static readonly Change Lobby = new(
        Convert.FromHexString("2CD1585DCF4346CF43002C9D5C24462CFF52272C934C2C924C2C944C2C924C550548"),
        Convert.FromHexString("2CD1585DCF4346CF43002C9D5C24462CFF52272C934C2C924C2C944C2C874D550548"), 0);

    /// <summary>
    /// updatePlayers. Ours, where it differs:
    /// <code>
    /// while (numChildren &gt; 5 &amp;&amp; numChildren &lt;= count) { card = new ChampionSelectPlayerRenderer(); card.slotIndex = numChildren - 1;
    ///     card.spectatorMode = isSpectating; addChild(card); }
    /// for (i = 0; i &lt; numChildren - 1; i++) { card = getChildAt(i + 1);   // the first child is the team's name; Riot's: this["player" + i], i &lt; 5
    ///     if (numChildren > 6) { if (count > 5) { card.scaleX = card.scaleY = 16 / 25; card.y = 40 + i * 61; }
    ///                            else { card.scaleX = card.scaleY = 1; card.y = 40 + i * 100; } } ...
    /// </code>
    /// </summary>
    private static readonly Change Select = new(
        Convert.FromHexString("D030240074D620805ED7240074D5D0669406127D0000D066940666D01374D5240074D61064000009D02CD417D2A066F316805ED7D3124E0000D2D10C110000D3D0669406D246"
        + "9D160161D70610050000D32061D706D22400AF2A1206000029D06696069612090000D32761C10A10160000D366D70612090000D32661C10A10050000D32761C10AD29174D6D2"
        + "60A0101594FFFF47"),
        Convert.FromHexString("D030240074D620805ED7240074D5D0669406120F0100D066940666D01374D510220000095D5E4A5E00805ED7D3D066DA0B2401A161910AD3D066980661F909D0D34FE00801D0"
        + "66DA0B24050E090000D066DA0BD116CBFFFF240074D610B9000009D0D22401A046AF1601805ED7D312A30000D066DA0B24060E4B0000D124050E270000D324102419A361F40B"
        + "D324102419A361F50BD32400618D0CD32428D2243DA2A061900C101D0000D3240161F40BD3240161F50BD32400618D0CD32428D22464A2A061900CD2D10C110000D3D0669406"
        + "D2469D160161D70610050000D32061D706D22400AF2A1206000029D06696069612090000D32761C10A10160000D366D70612090000D32661C10A10050000D32761C10AD29174"
        + "D6D2D066DA0B2401A1153BFFFF47"), 1);

    /// <summary>
    /// show. Ours, where it differs:
    /// <code>
    /// large = team.length > 5 || otherTeam.length > 5;
    /// the four side images and the line between the teams: visible = !large; eogScoreboard.verticalScrollPolicy = large ? "auto" : "off"; eogScoreboard.clipContent = large;
    /// eogScoreboard.setStyle("top", large ? HEADER_SPACE : 0);
    /// for each team: if (large) { row.scaleX = 49 / 50 (the scroll bar's room); row.y -= HEADER_SPACE; } up to eight rows instead of five;
    /// the other team's row: y = ((large ? eogScoreboard.numChildren : i + 5) * 39) + 10 + HEADER_SPACE
    /// </code>
    /// </summary>
    private static readonly Change Score = new(
        Convert.FromHexString("D03020808829D6D066FB0966DF7020132C0000D066EE2860905061914AD066F22860925061914AD066F02860A15061914AD066ED2860965061914A10280000D066EE28609F50"
        + "61914AD066F22860A35061914AD066F02860935061914AD066ED28609C5061914AD06684294FE070002400D510530000095D8829D066FB0966E17066E270D166D970D066FB09"
        + "D066FB0966E17066F93D4A882903808829D6D2240561F11ED260A2502404A0D12427A2A061F44AD0668429D24F985401D124041404000010140000C201D1D066FB0966E17066"
        + "E27066AB4A159BFFFF2400D510560000095D8829D066FB0966E17066E370D166D970D066FB09D066FB0966E17066F93D4A882903808829D6D2240561F11ED2D12405A02427A2"
        + "240AA060A250A061F44AD0668429D24F985401D124041404000010140000C201D1D066FB0966E17066E37066AB4A1598FFFFD0668429603266E470D066EA28272400264FD20D"
        + "05D0668429603266E570D066EA28272400264FD20D0547"),
        Convert.FromHexString("D03020808829D6D066FB0966DF7020132C0000D066EE2860905061914AD066F22860925061914AD066F02860A15061914AD066ED2860965061914A10280000D066EE28609F50"
        + "61914AD066F22860A35061914AD066F02860935061914AD066ED28609C5061914AD066FB0966E17066E27066AB4A2405175E0000D066FB0966E17066E37066AB4A2405174B00"
        + "00D066EE282661CE0BD066F2282661CE0BD066F0282661CE0BD066ED282661CE0BD066FF282661CE0BD06684292C924C618554D06684292761995BD06684292CB74324004FE6"
        + "5A0210480000D066EE282761CE0BD066F2282761CE0BD066F0282761CE0BD066ED282761CE0BD066FF282761CE0BD06684292C874D618554D06684292661995BD06684292CB7"
        + "4360A2504FE65A02D06684294FE070002400D510730000095D8829D066FB0966E17066E270D166D970D066FB09D066FB0966E17066F93D4A882903808829D6D2240561F11ED2"
        + "60A2502404A0D12427A2A061F44AD066EE2866CE0B11150000D224312432A361BA4CD2D266F44A60A250A161F44AD0668429D24F985401D124071404000010140000C201D1D0"
        + "66FB0966E17066E27066AB4A157BFFFF2400D5108C0000095D8829D066FB0966E17066E370D166D970D066FB09D066FB0966E17066F93D4A882903808829D6D2240561F11ED2"
        + "D066EE2866CE0B12080000D12405A010070000D066842966E7702427A2240AA060A250A061F44AD066EE2866CE0B11150000D224312432A361BA4CD2D266F44A60A250A161F4"
        + "4AD0668429D24F985401D124071404000010140000C201D1D066FB0966E17066E37066AB4A1562FFFFD0668429603266E470D066EA28272400264FD20D05D0668429603266E5"
        + "70D066EA28272400264FD20D0547"), 0);

    private static readonly Module[] Modules =
    [
        new("man", "mod_man.dat", "mod_man8.dat", "EndOfGameScoreboardPlayerRenderer", [Lobby, Score]),
        new("cs", "mod_cs.dat", "mod_cs8.dat", "ChampionSelectPlayerList", [Select]),
    ];

    public static string Apply(string airRoot) =>
        "eight a side, lobby and end of game: " + Apply(airRoot, Modules[0]) + "; champion select: " + Apply(airRoot, Modules[1]);

    private static string Apply(string airRoot, Module module)
    {
        try
        {
            var folder = Path.Combine(airRoot, "mod", module.Folder);
            string stock = Path.Combine(folder, module.File), changed = Path.Combine(folder, module.Changed);
            string[] lists = [Path.Combine(folder, "info.riotmod"), Path.Combine(folder, "dependencies.properties")];
            if (!File.Exists(stock) || !lists.All(File.Exists)) return "no " + module.File;
            string from = "mod/" + module.Folder + "/" + module.File, to = "mod/" + module.Folder + "/" + module.Changed;
            var texts = lists.Select(File.ReadAllText).ToArray();
            if (!texts.All(text => text.Contains(from, StringComparison.Ordinal) || text.Contains(to, StringComparison.Ordinal)))
                return "left as it is (not the 3.12 module)";
            var present = File.Exists(changed) && IsChanged(File.ReadAllBytes(changed), module);
            if (!present)
            {
                if (With(File.ReadAllBytes(stock), module) is not { } file) return "left as it is (not the 3.12 file)";
                Write(changed, file);
            }
            var named = true;
            for (var i = 0; i < lists.Length; i++)
            {
                if (!texts[i].Contains(from, StringComparison.Ordinal)) continue;
                named = false;
                Write(lists[i], System.Text.Encoding.UTF8.GetBytes(texts[i].Replace(from, to, StringComparison.Ordinal)));
            }
            return present && named ? "ready" : "changed";
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or InvalidDataException or IndexOutOfRangeException
                                              or ArgumentException or OverflowException) { return "left as it is (" + exception.Message + ")"; }
    }

    private static void Write(string path, byte[] bytes)
    {
        File.WriteAllBytes(path + ".amber", bytes);
        File.Move(path + ".amber", path, overwrite: true);
    }

    /// <summary>The stock file with the module's methods changed; null when one of them is not there exactly once.</summary>
    private static byte[]? With(byte[] swf, Module module)
    {
        foreach (var change in module.Changes)
        {
            if (SwfAbc.Holding(swf, module.Holding) is not { } abc || Find(abc, change.Stock) is not [var body]) return null;
            swf = abc.With([], body, body.CodeStart, change.Stock.Length, change.Ours, change.Stack);
        }
        return IsChanged(swf, module) ? swf : throw new InvalidDataException("the rewritten file does not read back");
    }

    private static bool IsChanged(byte[] swf, Module module) =>
        SwfAbc.Holding(swf, module.Holding) is { } abc && module.Changes.All(change => Find(abc, change.Ours).Length == 1 && Find(abc, change.Stock).Length == 0);

    private static SwfAbc.Body[] Find(SwfAbc abc, byte[] code) => AirLobbyBots.Find(abc, code);
}

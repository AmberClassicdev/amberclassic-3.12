using System.Security.Cryptography;

namespace Amberline.AirCompanion;

/// <summary>
/// NOT RETAIL (3.12 line, owner's request of 28 December 2026): the game may use up to 4 GB of addresses, the most a 32-bit program gets on 64-bit
/// Windows or Wine, where 3.12's executable stops at 2 GB (its header lacks IMAGE_FILE_LARGE_ADDRESS_AWARE).
/// <para>The stock executable is never touched: its SHA-256 is how the player tool, the host and the file share know the game. A changed copy is
/// written beside it, where the game finds its DLLs and data, and that copy is started. Deleting the copy, or a file named
/// <see cref="OffFile"/> beside it, goes back to the stock one, as does anything that goes wrong here: this never stops a start.</para>
/// <para>The mark alone is not enough. The game asks d3dx9_39.dll for the shader constant tables with D3DXGetShaderConstantTable, whose handles
/// are told from names by their sign: with a table above 2 GB the handle is read as a name and the game stops while it loads (seen in the real client
/// with the low 2 GB filled). D3DXGetShaderConstantTableEx with D3DXCONSTTABLE_LARGEADDRESSAWARE (0x20000) is Microsoft's answer. The two callers
/// (0xdc2c58 and 0xdc2dd5) only pass handles they were given, so they take the flag, and the import takes the other name.</para>
/// <para>The same copy carries the frame rate limits (<see cref="GameFrameLimits"/>), the windows' size on large screens
/// (<see cref="GameInterfaceScale"/>) and the teams of eight (<see cref="GameTeamSize"/>), and is not started without the files they read.</para>
/// </summary>
internal static class GameAddressSpace
{
    /// <summary>SHA-256 of the 3.12.0.258 executable, the only one that is changed.</summary>
    internal const string StockSha256 = "18523852F72A4DB43A50E2B7B9BDD1761DE3B16830C3AFC922CE5473CF94FD6A";
    internal const string ChangedSha256 = "DB70724EBB3567B16AC5DC514C31CD2ABBD1F65D2D2E10F50EF50469EE114ECC";
    internal const string CopyName = "League of Legends 4GB.exe";
    internal const string OffFile = "amberline-4gb-off.txt";

    /// <summary>Riot's signature, at the end of the file, does not hold for a changed copy, so the copy goes without it.</summary>
    private const int LengthWithoutSignature = 16_359_936;

    private static readonly (int Offset, byte[] Bytes)[] Changes =
    [
        (0x18E, [0x22]),                                  // Characteristics: + IMAGE_FILE_LARGE_ADDRESS_AWARE (0x20)
        (0x1D0, [0x9C, 0xB1, 0xF9]),                            // the header's checksum
        (0x210, new byte[8]),                             // no signature
        (0x2A0, [0x43]),                                  // .rdata's size, with the import's name below
        // Each caller clears its two locals through a register, which makes room for "push 0x20000" before the call.
        (0x9C203A, Convert.FromHexString("31DB895C24108D442410899C24A00100005068000002008B4500FF705890")),
        (0x9C21B8, Convert.FromHexString("31F68974240C8D44240C89B4249C0100005068000002008B03FF700890")),
        (0xAF7B0C, [0x24, 0x8B]),                         // the import's name, in both tables
        (0xD6E060, [0x24, 0x8B]),
        (0xD77924, [0xA0, 0x00, .. "D3DXGetShaderConstantTableEx"u8]),
        .. GameFrameLimits.Changes,
        .. GameInterfaceScale.Changes,
        .. GameTeamSize.Changes,
    ];

    /// <summary>The executable to start for the stock one, and the words for the start's log.</summary>
    internal static (string Executable, string State) Prepare(string stockExecutable)
    {
        var folder = Path.GetDirectoryName(Path.GetFullPath(stockExecutable))!;
        var copy = Path.Combine(folder, CopyName);
        string state;
        try
        {
            if (File.Exists(Path.Combine(folder, OffFile))) state = $"2 GB, the stock game ({OffFile})";
            else
            {
                var ready = File.Exists(copy) && Sha256(File.ReadAllBytes(copy)) == ChangedSha256;
                var changed = ready ? null : Changed(File.ReadAllBytes(stockExecutable));
                if (!ready && changed is null) state = "2 GB, the stock game (not the 3.12.0.258 executable)";
                else if (!GameFrameLimits.WriteMenu(folder)) state = "2 GB, the stock game (no options menu file)";
                else if (!GameInterfaceScale.WriteShop(folder)) state = "2 GB, the stock game (no shop file)";
                else if (!GameTeamSize.WriteInterface(folder)) state = "2 GB, the stock game (no scoreboard or interface file)";
                else if (changed is null) return (copy, "address space: 4 GB");
                else
                {
                    var temporary = copy + ".amberline-new";
                    File.WriteAllBytes(temporary, changed);
                    File.Move(temporary, copy, overwrite: true);
                    return (copy, "address space: 4 GB (copy written)");
                }
            }
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        { state = $"2 GB, the stock game ({exception.GetType().Name})"; }
        return (stockExecutable, "address space: " + state);
    }

    /// <summary>The changed copy's bytes, or null when these are not the stock executable's.</summary>
    internal static byte[]? Changed(byte[] stock)
    {
        if (Sha256(stock) != StockSha256) return null;
        var changed = stock[..LengthWithoutSignature];
        foreach (var (offset, bytes) in Changes) bytes.CopyTo(changed, offset);
        return Sha256(changed) == ChangedSha256 ? changed : null;
    }

    private static string Sha256(byte[] bytes) => Convert.ToHexString(SHA256.HashData(bytes));
}

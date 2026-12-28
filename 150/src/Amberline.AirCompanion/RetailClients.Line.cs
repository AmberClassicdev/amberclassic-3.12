// The 3.12 line's values for RetailClients (the shared part is host/src/Amberline.AirCompanion/RetailClients.cs). The 1.0.0.126 line
// has its own copy at this path. Linked as source into the Platform as well (150/src/Amberline.Platform/Amberline.Platform.csproj).
#if AMBERLINE_HOST_FOLDERS
namespace Amberline.Platform.Folders;
#else
namespace Amberline.AirCompanion;
#endif

/// <summary>
/// The pinned identity of this line's stock game: the patch's wording, the game executable's SHA-256, the client bundle's name and its game
/// folder, and the words the setup page uses for the download. The values were read from the game folder of
/// lol_game_client release 0.0.0.182 (3.12.0.258): 16,367,968 bytes. native/exehost still pins the 1.0.0.150 executable: it is not ported.
/// </summary>
internal static partial class RetailClients
{
    /// <summary>The patch these files are, in the words the setup page and the companion's pages use.</summary>
    internal const string Version = "3.12";

    /// <summary>The year the patch is from, in the words the setup page and the friend's invitation use ("the 2013 game").</summary>
    internal const string Year = "2013";

    /// <summary>SHA-256 of the stock <c>League of Legends.exe</c> 3.12.0.258 (16,367,968 bytes).</summary>
    internal const string GameExecutableSha256 = "18523852F72A4DB43A50E2B7B9BDD1761DE3B16830C3AFC922CE5473CF94FD6A";

    /// <summary>The client bundle's file name (the setup accepts the bundle as one zip).</summary>
    internal const string ClientBundleName = "patch-3.12-client-bundle.zip";

    /// <summary>
    /// Where the game's release folder lies in the client bundle, below the bundle's game folder (the one that holds <c>projects</c>): the
    /// 1.0.0.126 bundle holds <c>projects\lol_game_client\releases\0.0.0.51</c>. Empty where the bundle's game folder holds the executable itself,
    /// as the 1.0.0.132 and 1.0.0.150 bundles do (<c>game\League of Legends.exe</c> beside <c>DATA</c> and <c>LEVELS</c>).
    /// </summary>
    internal const string ClientBundleGame = "";

    /// <summary>The parenthesis of the setup page's game row that says what the download holds.</summary>
    internal const string GameFolderHint = "it holds League of Legends.exe, DATA and LEVELS";
}

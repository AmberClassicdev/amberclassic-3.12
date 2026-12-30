namespace Amberline.Data;

/// <summary>
/// NOT RETAIL: a champion added beside the 116 of 3.12.0.258. <see cref="OldKarma"/> is Karma as she was before her V3.5 rework (28 March 2013),
/// under a name of her own; the reworked Karma of 3.12 is unchanged. Her model, effects, spell data and texts are not in the 3.12 client: they are
/// installed in the game's DATA folder (donnees/outils/ancienne_karma.py makes them from the player's own files), and the champion is served
/// only where they are. Her gameplay is the 1.0.0.132 scripts: from V1.0.0.132 to V3.4 the patch notes change only her movement speed
/// (V1.0.0.152, 310 to 335), which is in her character data.
/// </summary>
public static class AddedChampions
{
    public const string OldKarma = "OldKarma";

    /// <summary>The champion's id in the AIR client; 43 is Karma's.</summary>
    public const int OldKarmaId = 1043;

    public static bool IsAdded(string name) => name.Equals(OldKarma, StringComparison.OrdinalIgnoreCase);

    public static bool IsAdded(int id) => id == OldKarmaId;

    /// <summary>The champion whose store prices an added one takes when the host's price list does not name her: OldKarma sells as Karma, skin for skin.</summary>
    public static int PricedAs(int id) => id == OldKarmaId ? 43 : id;

    /// <summary>Whether the champion can be played with these files: always for a champion of the release.</summary>
    public static bool Served(GameDataPaths paths, string name) =>
        !IsAdded(name) || File.Exists(paths.Data($"Characters/{OldKarma}/{OldKarma}.inibin"));

    /// <summary>
    /// The 1.0.0.132 path of an added champion's character script, or null for any other path. It is asked before the written scripts, whose
    /// CharScriptKarma.lua is the reworked Karma's.
    /// </summary>
    internal static string? CharacterScript132(string relativePath) =>
        relativePath.Replace('\\', '/').Equals("Characters/OldKarma/Scripts/CharScriptOldKarma.luaobj", StringComparison.OrdinalIgnoreCase)
            ? "Characters/Karma/Scripts/CharScriptKarma.luaobj" : null;
}

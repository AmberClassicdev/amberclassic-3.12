namespace Amberline.Simulation.BehaviorTrees;

/// <summary>
/// The opening ceremony's release time (the Dominion game start).
/// <para>
/// The 1.0.0.132 ceremony released the champions when the game time passed <see cref="ShippedReleaseSeconds"/>
/// (<c>LEVELS/Map8/Scripts/OdinScriptBehaviorTrees.xml</c>, tree <c>OdinOpeningCeremony</c>, the <c>GreaterFloat</c> node on
/// <c>CurrentTime</c> with <c>RightHandSide</c> 45, line 4746); no later client ships that file. Riot's server of 3.11 (five Crystal Scar
/// spectator replays) sends OnStartGameMessage3 at 30 s, message 1 ("30 seconds") at 50 s and message 2 ("the battle has begun") at 80 s, and
/// the stairs rise at 81 s: the release is 80 s. No Crystal Scar replay of 3.12 is at hand.
/// </para>
/// </summary>
public static class OpeningCeremonyTiming
{
    /// <summary>The 1.0.0.132 release, as the tree states it (OdinScriptBehaviorTrees.xml:4746).</summary>
    public const double ShippedReleaseSeconds = 45.0;

    /// <summary>The release (and the game start) of 3.11: 80 s.</summary>
    public const double ReleaseSeconds = 80.0;

    /// <summary>OnStartGameMessage3, the welcome (3.11 replays).</summary>
    public const double WelcomeSeconds = 30.0;

    /// <summary>OnStartGameMessage1, 30 s before the release (3.11 replays). The quest host sends it; the shipped node that ran at 0 s does not.</summary>
    public const double FirstAnnouncementSeconds = 50.0;

    private const string ShippedFile = "OdinScriptBehaviorTrees.xml";
    private const string CeremonyTree = "OdinOpeningCeremony";

    /// <summary>
    /// Returns the literal a binding should carry. Only the one shipped threshold changes: a <c>GreaterFloat</c> right-hand side of 45
    /// in the opening ceremony tree of the Crystal Scar's behaviour-tree file. Every other binding is returned as read.
    /// </summary>
    public static string ReleaseOverride(string source, string tree, string nodeType, string parameterName, string value)
    {
        var shipped = nodeType == "GreaterFloat" && parameterName == "RightHandSide" && tree == CeremonyTree
            && value == "45" && source.EndsWith(ShippedFile, StringComparison.OrdinalIgnoreCase);
        return shipped ? ReleaseSeconds.ToString(System.Globalization.CultureInfo.InvariantCulture) : value;
    }
}

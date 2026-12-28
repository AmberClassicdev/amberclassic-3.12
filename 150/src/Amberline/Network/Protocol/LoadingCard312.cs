namespace Amberline.Network.Protocol;

/// <summary>
/// What the 3.12 SynchVersion says about a player beside the match itself: the rank whose frame the loading screen draws, the summoner icon
/// and the Honor crests. The game client draws a frame for SILVER, GOLD, PLATINUM and DIAMOND (Data/LoadingScreen/s2Slices01) and clears
/// UNRANKED and BRONZE (0x9c53c0).
/// </summary>
/// <param name="Rank">One of <see cref="Ranks"/>; null: UNRANKED, what the replays carry for a player without one.</param>
/// <param name="Badges">The crest bits of the AIR client: 1 leader, 2 mentor, 4 teammate, 8 honorable opponent.</param>
public readonly record struct LoadingCard312(string? Rank = null, int IconId = 0, int Badges = 0)
{
    /// <summary>The ranks of the 3.12 clients (AIR's Summoner.TIER_ constants), lowest first. Challenger is not one of them.</summary>
    public static readonly string[] Ranks = ["UNRANKED", "BRONZE", "SILVER", "GOLD", "PLATINUM", "DIAMOND"];

    public const int AllyBadges = 0b0111, OpponentBadges = 0b1000;

    public void Validate()
    {
        if (Rank is not null && !Ranks.Contains(Rank)) throw new ArgumentException($"Unknown rank. Use one of: {string.Join(", ", Ranks)}.");
        if (IconId < 0) throw new ArgumentException("A summoner icon id is not negative.");
        if ((Badges & ~(AllyBadges | OpponentBadges)) != 0) throw new ArgumentException("Unknown Honor crest.");
    }
}

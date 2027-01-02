namespace Amberline.Core;

/// <summary>
/// NOT RETAIL (3.12 line, owner's request of 1 January 2027): a custom game takes up to eight champions a side, on every map. The 3.12 client's own
/// maps stop at five (three on Twisted Treeline) and its loading screen at twelve players, six a side, so a larger game needs the changed copy of the
/// game the companion starts (GameTeamSize). Queues keep the sizes they have.
/// </summary>
public static class RosterLimits
{
    public const int MaxTeamPlayers = 8;
    public const int MaxPlayers = 2 * MaxTeamPlayers;

    /// <summary>The largest team the client's <c>HeroSpawnOffsets.inibin</c> has places for.</summary>
    public const int PlacedTeamPlayers = 5;

    /// <summary>The players in the client's SynchVersion. The others follow it (<see cref="Network.Protocol.LoadingPackets.SynchVersionS2C"/>).</summary>
    public const int SynchVersionPlayers = 12;
}

using Amberline.Core;
using Amberline.Network.Protocol;

namespace Amberline.Simulation.Maps;

/// <summary>
/// The deaths of the Dragon and Baron Nashor on Summoner's Rift, as world events (<see cref="CombatPackets.OnKillMonster"/>). Riot's 3.12.0.258
/// replay seen from a player's seat holds the event for killers of both teams, and the client has a line for each side
/// (game_announcement_OnKillDragon_YourTeam_chat, _EnemyTeam_chat; OnKillWorm the same), so every client gets it.
/// Reconstruction: a death with no champion credited is not announced, since the line names one; no replay shows such a death.
/// </summary>
public static class RiftAnnouncements
{
    /// <summary>The announcement of a unit's death (<c>CombatService.UnitDied</c>), or null when it has none.</summary>
    public static PlaintextPacket? UnitDied(Entity unit, Entity? killer) =>
        unit.Kind == EntityKind.Neutral && killer is { UnitType: UnitType.Hero, Kind: EntityKind.Hero } && EventOf(unit.Name) is { } id
            ? CombatPackets.OnKillMonster(id, killer.NetId, unit.NetId)
            : null;

    private static byte? EventOf(string name) => name.ToLowerInvariant() switch
    {
        "dragon" => CombatPackets.KillDragon,
        "worm" => CombatPackets.KillWorm,
        _ => null,
    };
}

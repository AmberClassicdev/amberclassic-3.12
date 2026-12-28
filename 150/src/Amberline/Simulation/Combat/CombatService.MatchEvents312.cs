using Amberline.Core;

namespace Amberline.Simulation.Combat;

/// <summary>
/// 3.12: the match events Riot's server sent beside a death, from which the client makes its announcements (Announcements_*.ini). A transport
/// without it (the checks' own) gets the multi-kill event alone, as before.
/// </summary>
public interface IMatchEventTransport312
{
    void SendStructureDie(Entity structure, uint killerNetId, IReadOnlyList<Entity> assistants);
    void SendChampionKill(Entity killer, Entity victim, int count, bool endsSpree);
}

public sealed partial class CombatService
{
    /// <summary>
    /// The kills in a row from which a victim's death is a shutdown. Four 3.12 replays: 14 of 14 shutdown events on a victim with three or
    /// more, none of the 160 others.
    /// </summary>
    public const int SpreeKills = 3;

    // The champions that hit each standing turret or inhibitor. Apart from _assistCredits, which decide who is paid for a kill.
    private readonly Dictionary<uint, Dictionary<uint, AssistCredit>> _structureCredits = new();

    private static bool HasDeathEvent(Entity unit) => unit.UnitType == UnitType.Turret || unit.Kind == EntityKind.Inhibitor;

    private void RecordStructureDamage(Entity? sourceHero, Entity target, double amount, DamageType type)
    {
        if (amount <= 0.0 || sourceHero is null || !HasDeathEvent(target) || !WorldState.IsEnemy(sourceHero, target)) return;
        if (!_structureCredits.TryGetValue(target.NetId, out var credits)) _structureCredits[target.NetId] = credits = new();
        if (!credits.TryGetValue(sourceHero.NetId, out var credit)) credits[sourceHero.NetId] = credit = new AssistCredit();
        credit.ExpiresAt = _time + AssistCreditSeconds;
        credit.LastDamageAt = _time;
        AddHit(credit, amount, type);
    }

    /// <summary>
    /// Riot's order: OnDeathAssist for each assistant, with no gold, then OnTurretDie or OnDampenerDie, then the death. The assistants are the
    /// champions that hit the building in the last 15 s (37 deaths in seven replays: a hit 7.8 s old counts, one 15.4 s old does not). When a
    /// minion takes the last hit it stays the killer of the event, and the last champion to hit is no assistant (three deaths of three).
    /// </summary>
    private void SendStructureDeathEvent(Entity structure, uint killerNetId)
    {
        _structureCredits.Remove(structure.NetId, out var credits);
        if (_transport is not IMatchEventTransport312 events) return;
        var recent = (credits ?? new()).Where(pair => pair.Value.ExpiresAt >= _time && _world.Get(pair.Key) is not null)
            .OrderByDescending(pair => pair.Value.LastDamageAt).ToArray();
        var credited = ResolveHeroOwner(_world.Get(killerNetId))?.NetId ?? recent.FirstOrDefault().Key;
        var shares = recent.Where(pair => pair.Key != credited)
            .Select(pair => AssistShare(_world.Get(pair.Key)!, pair.Value)).ToArray();
        if (shares.Length > 0 && _world.Get(killerNetId) is { } killer && _transport is IAssistEventTransport150 assistEvents)
            assistEvents.SendDeathAssists(structure, killer, 0.0, shares);
        events.SendStructureDie(structure, killerNetId, shares.Select(share => share.Assistant).ToArray());
    }
}

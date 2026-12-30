using Amberline.Network.Protocol;

namespace Amberline.Network.Replication;

/// <summary>
/// 3.12: a unit's targetability, sent again after a change.
/// <para>
/// IsTargetable and IsTargetableToTeam go to the client as a replication block of their own (Patch150Wire.Targetable), reliable on channel 3,
/// in the set (3) that also holds a champion's health, mana and speed. The stat blocks of that set go unsequenced on channel 4, and the client
/// takes a set only when its sync id is above the one it holds. When the datagram with the targetability is lost, or waits behind a lost one,
/// the next stat block gets there first and the late block is dropped for good: the client keeps a champion it can no longer target,
/// its bar and name faded, until its next change. This store held the state as sent, so nothing repaired it.
/// </para>
/// <para>
/// NOT RETAIL: each change is sent again after <see cref="TargetableRepeats"/>, under a new sync id each time. Riot's server is not
/// recovered on this point. A state the client already holds changes nothing there.
/// </para>
/// </summary>
public sealed partial class ClientReplicationStore
{
    /// <summary>Game time from a change of targetability to each repeat of it.</summary>
    internal static readonly double[] TargetableRepeats = [0.25, 1.0, 3.0];

    // Per unit: the game time its state was first seen by TakeBatch (NaN until then) and the repeats already sent.
    private readonly Dictionary<uint, (double Since, int Sent)> _targetableRepeats = new();

    private void RepeatTargetable(uint unit, bool repeat)
    {
        // A new unit is targetable to all on the client before any packet says so.
        if (repeat) _targetableRepeats[unit] = (double.NaN, 0);
        else _targetableRepeats.Remove(unit);
    }

    private List<PlaintextPacket> DueTargetableRepeats(double now)
    {
        var due = new List<PlaintextPacket>();
        if (_targetableRepeats.Count == 0) return due;
        foreach (var (unit, (since, sent)) in _targetableRepeats.ToArray())
        {
            if (double.IsNaN(since))
            {
                _targetableRepeats[unit] = (now, 0);
                continue;
            }
            if (now - since < TargetableRepeats[sent] - 1e-6) continue;
            var (targetable, toTeam) = _targetable[unit];
            due.Add(CombatPackets.UnitTargetableStatus(unit, targetable != 0, toTeam));
            if (sent + 1 < TargetableRepeats.Length) _targetableRepeats[unit] = (since, sent + 1);
            else _targetableRepeats.Remove(unit);
        }
        return due;
    }
}

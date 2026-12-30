using Amberline.Network.Protocol;

namespace Amberline.Network.Replication;

/// <summary>
/// A new unit's values, sent again after its creation.
/// <para>
/// A unit's creation goes reliable on channel 3, its values (speed, health, damage...) unsequenced on channel 4. The client drops the values of a
/// unit it does not have yet, and still acknowledges the packet (0xA8). When they are lost, or get there before a creation that ENet sends
/// again, only a champion's come again (its stat block, every second): a lane minion kept speed 0, stood still on the client and
/// jumped to each new route, every 2 s. Seen in the 3.12 client: actor speed 0 on the ones read.
/// </para>
/// <para>
/// NOT RETAIL: the values this client was last sent go again after <see cref="ValueRepeats"/>, and so do a minion's after its speed changes.
/// Riot's server is not recovered on this point. A value the client already holds changes nothing there.
/// </para>
/// </summary>
public sealed partial class ClientReplicationStore
{
    /// <summary>Game time from a unit's creation, or a minion's change of speed, to each repeat of its values.</summary>
    internal static readonly double[] ValueRepeats = [0.25, 1.0, 3.0];

    // mMoveSpeed of a minion: MAP bit 2 (CombatPackets.MinionStats).
    private const int SpeedRegistry = 3;
    private const uint SpeedBit = 1u << 2;

    // Per unit: the game time its creation or change was first seen by TakeBatch (NaN until then) and the repeats already sent.
    private readonly Dictionary<uint, (double Since, int Sent)> _valueRepeats = new();
    private readonly HashSet<uint> _minions = new();

    private void RepeatValues(uint unit) => _valueRepeats[unit] = (double.NaN, 0);

    private void ForgetValueRepeats(uint unit)
    {
        _valueRepeats.Remove(unit);
        _minions.Remove(unit);
    }

    /// <summary>Puts the values that are due in the held batch; a newer value held there stays.</summary>
    private void HoldValueRepeats(double now)
    {
        if (_valueRepeats.Count == 0) return;
        foreach (var (netId, (since, sent)) in _valueRepeats.ToArray())
        {
            if (double.IsNaN(since))
            {
                _valueRepeats[netId] = (now, 0);
                continue;
            }
            if (now - since < ValueRepeats[sent] - 1e-6) continue;
            if (sent + 1 < ValueRepeats.Length) _valueRepeats[netId] = (since, sent + 1);
            else _valueRepeats.Remove(netId);
            if (!_units.TryGetValue(netId, out var unit) || unit.Applied.All(mask => mask == 0)) continue;
            if (_held.Count == 0)
            {
                _heldChannel = LeagueProtocolConstants.CombatChannel;
                _heldEncrypt = true;
            }
            if (!_held.TryGetValue(netId, out var held))
            {
                _held[netId] = held = new HeldUnit();
                _heldOrder.Add(netId);
            }
            for (var registry = 0; registry < Registries; registry++)
            {
                var missing = unit.Applied[registry] & ~held.Masks[registry];
                if (missing == 0) continue;
                for (var bit = 0; bit < 32; bit++)
                    if ((missing & (1u << bit)) != 0) held.Values[registry * 32 + bit] = unit.Values(registry)[bit];
                held.Masks[registry] |= missing;
                _heldSync = Math.Max(_heldSync, unit.Sync[registry]);
                // The next block that carries them has no second copy to send.
                unit.Repeat[registry] |= missing;
                unit.Unconfirmed[registry] &= ~missing;
            }
            _heldReferences.Add(new LeaguePacketEntityReference(LeaguePacketEntityRole.World, netId));
        }
    }
}

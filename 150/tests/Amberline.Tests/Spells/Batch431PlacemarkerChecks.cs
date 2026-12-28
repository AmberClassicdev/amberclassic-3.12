using System.Buffers.Binary;
using System.Text.Json;
using Amberline.Core;
using Amberline.Network.Protocol;

namespace Amberline.Tests;

/// <summary>Xerath's R warning reaches both clients unbound, once per shot, and is not removed before the hit.</summary>
public static partial class ChampionLiveRegressionChecks
{
    // The 3.11 replay draws the warning at the cast, at the shot's point, bound to nothing. The launcher cube still dies in the shot's hit.
    [Check("scripting.bb-xerath-r-warning-is-sent-unbound-to-both-clients-until-the-hit")]
    public static void XerathRWarningIsSentUnboundUntilTheHit()
    {
        using var match = new Match("Xerath", Team.Order, enemyChampion: "Orianna");
        match.Clear();
        TestAssert.True(match.TryCastGround(0, 3, match.Hero(1).Position), "Xerath R is cast at the foe");
        var green = SpellPackets.BuffNameHash("Xerath_E_cas_green");
        var red = SpellPackets.BuffNameHash("Xerath_E_cas_red");
        var seen = new int[match.Captures.Count];
        var warnings = new List<(int Observer, uint Id, JsonElement Effect)>();
        var killedAt = new Dictionary<uint, double>();
        double? death = null;
        for (var tick = 0; tick < 90; tick++)
        {
            match.Runtime.Tick(1.0 / 30.0);
            var now = match.Runtime.Combat.CurrentTime;
            for (var observer = 0; observer < match.Captures.Count; observer++)
            {
                var packets = match.Captures[observer].Packets;
                for (; seen[observer] < packets.Count; seen[observer]++)
                {
                    var packet = packets[seen[observer]];
                    var opcode = packet.Plaintext.Span[0];
                    if (opcode == 0x8D)
                    {
                        foreach (var group in Decode(packet).GetProperty("groups").EnumerateArray())
                        {
                            if (group.GetProperty("effect_name_hash").GetUInt32() != (observer == 0 ? green : red)) continue;
                            foreach (var effect in group.GetProperty("effects").EnumerateArray())
                                warnings.Add((observer, effect.GetProperty("net_assigned_id").GetUInt32(), effect));
                        }
                    }
                    else if (opcode == 0x3D && observer == 0)
                        killedAt.TryAdd(BinaryPrimitives.ReadUInt32LittleEndian(packet.Plaintext.Span[5..]), now);
                    else if (opcode == 0xA7 && observer == 0)
                        death ??= now;
                }
            }
        }
        TestAssert.True(warnings.Any(warning => warning.Observer == 0), "the caster's client gets the warning (Xerath_E_cas_green)");
        TestAssert.True(warnings.Any(warning => warning.Observer == 1), "the foe's client gets the warning (Xerath_E_cas_red)");
        foreach (var (observer, _, effect) in warnings)
        {
            TestAssert.Equal(0u, effect.GetProperty("bind_netid").GetUInt32(),
                $"observer {observer}: the warning is sent unbound at the cube's point (bind 0, batch 397 rule for a NoRender placemarker)");
            TestAssert.Equal(0u, effect.GetProperty("target_netid").GetUInt32(), $"observer {observer}: its target is unbound too (target 0)");
        }
        TestAssert.True(death is not null, "the launcher cube dies in the shot's hit (0xA6)");
        foreach (var observer in new[] { 0, 1 })
            TestAssert.Equal(1, warnings.Count(warning => warning.Observer == observer), $"observer {observer}: one warning per shot");
        // Riot's 3.11 replay (30 warnings) never removes the warning: it runs out by itself.
        foreach (var (_, id, _) in warnings.Where(warning => warning.Observer == 0))
            TestAssert.True(!killedAt.TryGetValue(id, out var at) || at >= death!.Value - 1e-6, $"the warning {id} is not removed before the hit at {death!.Value:F3}");
    }
}

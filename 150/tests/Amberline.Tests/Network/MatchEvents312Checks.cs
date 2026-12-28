using System.Buffers.Binary;
using Amberline.Network.Protocol;

namespace Amberline.Tests.Network;

/// <summary>3.12: the events the client makes its kill and building announcements from, as Riot's server sent them.</summary>
public static class MatchEvents312Checks
{
    private static byte[] Wire(PlaintextPacket packet) =>
        Patch312Wire.ToClient(packet.Channel, packet.Plaintext.ToArray(), new Patch150Units())!;

    [Check("protocol.312-structure-die-event")]
    public static void StructureDie()
    {
        // 3.12 replay: turret 0x40000013 falls to 0x4000001E with one assistant, 0x40000020.
        var turret = Wire(CombatPackets.StructureDie(0x40000013, turret: true, 0x4000001E, [0x40000020]));
        TestAssert.Equal("A31300004024" + "1E000040" + "00000000" + "01000000" + "20000040" + new string('0', 88), Convert.ToHexString(turret));
        var inhibitor = Wire(CombatPackets.StructureDie(0xFFFF8F1F, turret: false, 0x4000001D, []));
        TestAssert.Equal((byte)31, inhibitor[5], "OnDampenerDie");
        TestAssert.Equal(66, inhibitor.Length);
    }

    [Check("protocol.312-champion-kill-event")]
    public static void ChampionKill()
    {
        foreach (var (count, spree, id) in new[]
        {
            (1, false, 6), (2, false, 10), (3, false, 11), (4, false, 12), (5, false, 13), (6, false, 14),
            (1, true, 55), (2, true, 62), (3, true, 63), (4, true, 64), (5, true, 65), (6, true, 66),
        })
        {
            var wire = Wire(CombatPackets.ChampionKill(0x4000001A, 0x4000001F, count, spree));
            TestAssert.Equal(11, wire.Length);
            TestAssert.Equal((byte)0xA3, wire[0]);
            TestAssert.Equal((byte)id, wire[5], $"{count} in a row, ends a spree: {spree}");
            TestAssert.Equal(0x4000001Fu, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(6)), "victim");
            TestAssert.Equal((byte)(spree ? 1 : 0), wire[10]);
        }
    }
}

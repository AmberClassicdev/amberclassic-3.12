namespace Amberline.Network.Diagnostics;

/// <summary>
/// DIAGNOSTICS (not retail): packets and bytes per type and direction, for the <c>packets.by-type</c> line of the session log. Every packet
/// is counted: the packet details (<c>PKT</c> lines) stop at 100 a second, which misses most of a ten-player game. Counting one is two
/// additions in a fixed table.
/// <para>
/// A type is the channel and the server's own opcode, as in the <c>PKT</c> lines. The bytes are those of the 3.12 packet before the batches of
/// channel 3 (Patch150Batch), which leave out repeated headers; what really leaves for a player is in <c>connection.health</c>.
/// </para>
/// </summary>
public sealed class PacketCounters
{
    private const int Channels = 8;
    private readonly long[] _packets = new long[2 * Channels * 256];
    private readonly long[] _bytes = new long[2 * Channels * 256];

    /// <summary>Counts one packet. Channel 0 (the key check) and an empty packet have no type to log.</summary>
    public void Count(bool sent, int channel, byte opcode, int bytes)
    {
        if (channel is <= 0 or >= Channels) return;
        var index = ((sent ? Channels : 0) + channel) * 256 + opcode;
        _packets[index]++;
        _bytes[index] += bytes;
    }

    /// <summary>What was counted since the last call, the most bytes first: "channel/opcode name" to [packets, bytes].</summary>
    public (Dictionary<string, long[]> Sent, Dictionary<string, long[]> Received) Take()
    {
        var counted = (Direction(Channels), Direction(0));
        Array.Clear(_packets);
        Array.Clear(_bytes);
        return counted;
    }

    private Dictionary<string, long[]> Direction(int first) =>
        Enumerable.Range(first * 256, Channels * 256).Where(index => _packets[index] != 0).OrderByDescending(index => _bytes[index])
            .ToDictionary(index => Name((byte)(index / 256 - first), (byte)index), index => new[] { _packets[index], _bytes[index] }, StringComparer.Ordinal);

    private static string Name(byte channel, byte opcode) => $"{channel}/0x{opcode:X2} {WirePacketDecoder.LogName(opcode, channel)}";
}

using System.Buffers.Binary;
using Amberline.Core;

namespace Amberline.Network.Protocol;

/// <summary>
/// The 3.12.0.258 ping categories, by the numbers of the client. Thirty-odd 3.11 and 3.12 replays (2 927 pings) hold all of them but
/// <see cref="Charge"/>, which no key and no menu of the 3.12 client sends.
/// </summary>
public enum MapPingCategory : byte
{
    /// <summary>The alert ping (evntPlayerPing, evntPlayerPingCursor); on a unit, the target call.</summary>
    Offense = 0,
    Charge = 1,
    /// <summary>The menu's Danger (evtPlayerPingRadialDanger).</summary>
    Danger = 2,
    /// <summary>The menu's Enemy Missing (evtPlayerPingMIA).</summary>
    MissingEnemy = 3,
    /// <summary>The menu's On My Way (evtPlayerPingOMW).</summary>
    OnMyWay = 4,
    /// <summary>The retreat ping (evntPlayerPingDanger, evntPlayerPingCursorDanger).</summary>
    GetBack = 5,
    /// <summary>The menu's Assist Me (evtPlayerPingComeHere).</summary>
    AssistMe = 6,
}

public readonly record struct MapPingRequest(
    uint ActorNetId,
    Position3 Position,
    uint TargetNetId,
    MapPingCategory Category);

public readonly record struct MapPingNotification(
    uint SenderNetId,
    uint SourceNetId,
    Position3 Position,
    uint TargetNetId,
    MapPingCategory Category,
    bool PlayAudio,
    bool ShowChat,
    bool PingThrottled,
    bool PlayVoice);

/// <summary>
/// Typed map-ping wire builders and bounded decoders.
///
/// The native structs have a five-byte packet header.  The patch-126 client
/// leaves the C2S header word zero; the authenticated session supplies the
/// actor.  S2C leaves its header word zero too (every ping of the 3.11 and 3.12 replays) and carries the source in its own four-byte
/// field; the flags are 0xB0 on a player's ping: audio, chat line and voice.  Cipher padding
/// is accepted only at the exact legacy block boundary and only as zeroes.
/// </summary>
public static class PingPackets
{
    public const byte ClientOpcode = 0x5B;
    public const byte ServerOpcode = 0x47;
    public const byte Channel = LeagueProtocolConstants.CombatChannel;
    public const int ClientLength = 22;
    public const int ServerLength = 26;
    public const int PingBurstCapacity = 6;
    public const double PingRefillSeconds = 3.0;

    public static PlaintextPacket MapPingRequest(
        uint actorNetId,
        Position3 position,
        uint targetNetId,
        MapPingCategory category)
    {
        RequireCategory(category);
        RequirePosition(position);
        using var writer = ProtocolEncoding.Writer(ClientLength, out var stream);
        writer.Write(ClientOpcode);
        writer.Write(actorNetId);
        WritePosition(writer, position);
        writer.Write(targetNetId);
        writer.Write((byte)category);
        writer.Flush();
        RequireLength(stream, ClientLength, nameof(MapPingRequest));
        return ProtocolEncoding.Packet(
            1,
            ProtocolEncoding.Finish(stream),
            encrypt: true,
            LeaguePacketReliability.Reliable,
            actorNetId == 0
                ? Array.Empty<LeaguePacketEntityReference>()
                : new[] { new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, actorNetId) });
    }

    public static PlaintextPacket MapPingNotification(
        uint senderNetId,
        Position3 position,
        uint targetNetId,
        MapPingCategory category,
        bool playAudio = true,
        bool showChat = true,
        bool pingThrottled = false,
        bool playVoice = true)
    {
        RequireCategory(category);
        RequirePosition(position);
        using var writer = ProtocolEncoding.Writer(ServerLength, out var stream);
        writer.Write(ServerOpcode);
        writer.Write(0u);
        WritePosition(writer, position);
        writer.Write(targetNetId);
        writer.Write(senderNetId);
        writer.Write((byte)((byte)category |
            (playAudio ? 1 << 4 : 0) |
            (showChat ? 1 << 5 : 0) |
            (pingThrottled ? 1 << 6 : 0) |
            (playVoice ? 1 << 7 : 0)));
        writer.Flush();
        RequireLength(stream, ServerLength, nameof(MapPingNotification));
        var references = new List<LeaguePacketEntityReference>(2);
        if (senderNetId != 0)
            references.Add(new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, senderNetId));
        if (targetNetId != 0)
            references.Add(new LeaguePacketEntityReference(LeaguePacketEntityRole.Target, targetNetId));
        return ProtocolEncoding.Packet(Channel, ProtocolEncoding.Finish(stream), encrypt: true,
            LeaguePacketReliability.Reliable, references.ToArray());
    }

    public static bool TryReadRequest(ReadOnlySpan<byte> payload, out MapPingRequest request)
    {
        request = default;
        if (!HasOnlyZeroPadding(payload, ClientLength) || payload[0] != ClientOpcode)
            return false;
        var position = ReadPosition(payload[5..]);
        var categoryBits = payload[21];
        if (!TryReadCategory(categoryBits, out var category) ||
            !IsOnAMap(position))
            return false;
        request = new(
            BinaryPrimitives.ReadUInt32LittleEndian(payload[1..5]),
            position,
            BinaryPrimitives.ReadUInt32LittleEndian(payload[17..21]),
            category);
        return true;
    }

    public static bool TryReadNotification(
        ReadOnlySpan<byte> payload, out MapPingNotification notification)
    {
        notification = default;
        if (!HasOnlyZeroPadding(payload, ServerLength) || payload[0] != ServerOpcode)
            return false;
        var position = ReadPosition(payload[5..]);
        var flags = payload[25];
        var senderNetId = BinaryPrimitives.ReadUInt32LittleEndian(payload[1..5]);
        var sourceNetId = BinaryPrimitives.ReadUInt32LittleEndian(payload[21..25]);
        if (!TryReadCategory(flags, out var category) || !IsFinite(position) || senderNetId != 0 || sourceNetId == 0)
            return false;
        notification = new(
            senderNetId,
            sourceNetId,
            position,
            BinaryPrimitives.ReadUInt32LittleEndian(payload[17..21]),
            category,
            (flags & (1 << 4)) != 0,
            (flags & (1 << 5)) != 0,
            (flags & (1 << 6)) != 0,
            (flags & (1 << 7)) != 0);
        return true;
    }

    public static bool IsMapBounded(Position3 position, NavigationBounds bounds)
    {
        return IsFinite(position) &&
            position.X >= bounds.MinX && position.X <= bounds.MaxX &&
            position.Z >= bounds.MinZ && position.Z <= bounds.MaxZ;
    }

    private static void RequireCategory(MapPingCategory category)
    {
        if (!IsPlayerCategory(category))
            throw new ArgumentOutOfRangeException(nameof(category));
    }

    private static void RequirePosition(Position3 position)
    {
        if (!IsFinite(position))
            throw new ArgumentOutOfRangeException(nameof(position), "Map-ping positions must be finite.");
    }

    private static bool IsFinite(Position3 position) =>
        double.IsFinite(position.X) && double.IsFinite(position.Y) && double.IsFinite(position.Z);

    // NOT RETAIL: X and Z far past any map are refused; a ping is relayed to the sender's whole team. The height is left as sent.
    private static bool IsOnAMap(Position3 position) =>
        IsFinite(position) && Math.Abs(position.X) <= 1_000_000.0 && Math.Abs(position.Z) <= 1_000_000.0;

    private static bool TryReadCategory(byte bits, out MapPingCategory category)
    {
        category = (MapPingCategory)(bits & 0x0F);
        return IsPlayerCategory(category);
    }

    private static bool IsPlayerCategory(MapPingCategory category) =>
        category is MapPingCategory.Offense or (>= MapPingCategory.Danger and <= MapPingCategory.AssistMe);

    private static bool HasOnlyZeroPadding(ReadOnlySpan<byte> payload, int length)
    {
        var paddedLength = checked((length + LegacyBlowfish.BlockSize - 1) /
            LegacyBlowfish.BlockSize * LegacyBlowfish.BlockSize);
        if (payload.Length != length && payload.Length != paddedLength)
            return false;
        for (var i = length; i < payload.Length; i++)
            if (payload[i] != 0) return false;
        return true;
    }

    private static Position3 ReadPosition(ReadOnlySpan<byte> payload)
    {
        return new(
            BitConverter.Int32BitsToSingle(BinaryPrimitives.ReadInt32LittleEndian(payload[0..4])),
            BitConverter.Int32BitsToSingle(BinaryPrimitives.ReadInt32LittleEndian(payload[4..8])),
            BitConverter.Int32BitsToSingle(BinaryPrimitives.ReadInt32LittleEndian(payload[8..12])));
    }

    private static void WritePosition(BinaryWriter writer, Position3 position)
    {
        writer.Write(ProtocolEncoding.Float32(position.X, nameof(position)));
        writer.Write(ProtocolEncoding.Float32(position.Y, nameof(position)));
        writer.Write(ProtocolEncoding.Float32(position.Z, nameof(position)));
    }

    private static void RequireLength(MemoryStream stream, int expected, string name)
    {
        if (stream.Length != expected)
            throw new InvalidOperationException($"{name} must be {expected} bytes, got {stream.Length}.");
    }
}

/// <summary>
/// Reconstruction: per-player ping budget, <see cref="PingPackets.PingBurstCapacity"/> pings that come back one every
/// <see cref="PingPackets.PingRefillSeconds"/> seconds. In the 3.11 and 3.12 replays 17 players send six pings within four seconds and
/// none a seventh within seven; the budget refuses none of their 2 927 pings. The 3.12 client's DATA/Globals/PingLimit.inibin holds 6
/// and 3.0, and 4, 5, 10, 15 and 25, whose hashed names are not in the client: what those five do is unknown and left out.
/// </summary>
public sealed class PingRateLimiter
{
    private readonly Dictionary<ulong, Budget> _budgets = new();

    public PingRateLimiter() { }

    public bool TryTake(ulong playerId, double now)
    {
        if (playerId == 0 || !double.IsFinite(now)) return false;
        var left = _budgets.TryGetValue(playerId, out var budget)
            ? Math.Min(PingPackets.PingBurstCapacity, budget.Left + Math.Max(0.0, now - budget.At) / PingPackets.PingRefillSeconds)
            : PingPackets.PingBurstCapacity;
        var taken = left >= 1.0;
        _budgets[playerId] = new Budget(now, taken ? left - 1.0 : left);
        return taken;
    }

    private readonly record struct Budget(double At, double Left);
}

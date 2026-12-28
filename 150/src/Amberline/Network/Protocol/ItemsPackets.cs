using System.Buffers.Binary;
using Amberline.Simulation;

namespace Amberline.Network.Protocol;

public readonly record struct ShopOpenRequest(uint Header);
public readonly record struct BuyItemRequest(uint SenderNetId, uint ItemId);
public readonly record struct RemoveItemRequest(uint SenderNetId, byte Slot, bool Sell);
public readonly record struct SwapItemRequest(uint SenderNetId, byte SourceSlot, byte DestinationSlot);

public static class ItemsPackets
{
    // Shipped TEMPORARY_ITEM_SLOT_START. Retail's item routine places, uses
    // and removes a useOnBought item; using a visible slot would destroy it.
    public const int TemporaryItemSlot = 7;

    public static ShopOpenRequest ParseShopOpen(ReadOnlySpan<byte> payload)
    {
        Require(payload, 0x61, 5);
        return new(BinaryPrimitives.ReadUInt32LittleEndian(payload[1..]));
    }

    public static BuyItemRequest ParseBuyItem(ReadOnlySpan<byte> payload)
    {
        Require(payload, 0x88, 9);
        return new(
            BinaryPrimitives.ReadUInt32LittleEndian(payload[1..]),
            BinaryPrimitives.ReadUInt32LittleEndian(payload[5..]));
    }

    public static RemoveItemRequest ParseRemoveItem(ReadOnlySpan<byte> payload)
    {
        Require(payload, 0x09, 6);
        var packed = payload[5];
        return new(
            BinaryPrimitives.ReadUInt32LittleEndian(payload[1..]),
            (byte)(packed & 0x7F),
            (packed & 0x80) != 0);
    }

    public static SwapItemRequest ParseSwapItem(ReadOnlySpan<byte> payload)
    {
        Require(payload, 0x23, 7);
        return new(
            BinaryPrimitives.ReadUInt32LittleEndian(payload[1..]),
            payload[5],
            payload[6]);
    }

    public static PlaintextPacket BuyItem(
        uint heroNetId,
        int slot,
        uint itemId,
        int itemsInSlot,
        bool useOnBought,
        int charges = 0)
    {
        // The 132 packet has no charges; a 13th byte carries them to the 3.12 form (Patch150Shop.BuyItemAnswer, Patch312Wire.BuyItemAnswer).
        using var writer = ProtocolEncoding.Writer(charges > 0 ? 13 : 12, out var stream);
        writer.Write((byte)0x73);
        writer.Write(heroNetId);
        writer.Write((byte)slot);
        writer.Write(itemId);
        writer.Write((byte)itemsInSlot);
        writer.Write((byte)(useOnBought ? 1 : 0));
        if (charges > 0) writer.Write(checked((byte)charges));
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    // Bit 7 of the slot: a sale (246 of the 253 set in the 3.11 and 3.12 replays stand alone; a recipe's components and a used-up item leave it clear).
    public static PlaintextPacket RemoveItem(uint heroNetId, int slot, int count, bool sold = false)
    {
        using var writer = ProtocolEncoding.Writer(7, out var stream);
        writer.Write((byte)0x0B);
        writer.Write(heroNetId);
        writer.Write((byte)(sold ? slot | 0x80 : slot));
        writer.Write((byte)count);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    public static PlaintextPacket SwapItem(uint heroNetId, int sourceSlot, int destinationSlot)
    {
        using var writer = ProtocolEncoding.Writer(7, out var stream);
        writer.Write((byte)0x45);
        writer.Write(heroNetId);
        writer.Write((byte)sourceSlot);
        writer.Write((byte)destinationSlot);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    /// <summary>
    /// The server's own number for SetShopEnabled, which has no 132 packet; <c>Patch150Wire</c> sends it as the 150 opcode 0xED
    /// (PKT_S2C_SetShopEnabled_s by the client's OnNetworkRegister RTTI): [0xED][hero u32][enabled u8], 6 bytes.
    /// </summary>
    public const byte SetShopEnabledOpcode = 0xF9;

    /// <summary>
    /// The server's own number for S2C_SetItemCharges, which has no 132 or 150 packet; <c>Patch150Wire</c> gives it the 3.12 opcode 0xFD:
    /// [0xFD][hero u32][slot u8][charges u8], 7 bytes (protocole/PROTOCOLE-312.md, seen in the 3.12 replays).
    /// </summary>
    public const byte SetItemChargesOpcode = 0xF6;

    public static PlaintextPacket SetItemCharges(uint heroNetId, int slot, int charges)
    {
        using var writer = ProtocolEncoding.Writer(7, out var stream);
        writer.Write(SetItemChargesOpcode);
        writer.Write(heroNetId);
        writer.Write((byte)slot);
        writer.Write((byte)charges);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    /// <summary>The server's own number for C2S_UndoItemReq (3.12 opcode 0x10A, 7 bytes: 0xFE, the hero, the opcode; the client's builder at 0x8e5270).</summary>
    public const byte UndoItemOpcode = 0xFD;

    public static uint ParseUndoItem(ReadOnlySpan<byte> payload)
    {
        Require(payload, UndoItemOpcode, 7);
        return BinaryPrimitives.ReadUInt32LittleEndian(payload[1..]);
    }

    public const ushort SetUndoEnabled312 = 0x10B;
    public const ushort SetInventory312 = 0x10C;

    /// <summary>S2C_SetUndoEnabled: how many purchases and sales the shop's Undo button can take back. The owner's client alone (the 3.12 player replays).</summary>
    public static PlaintextPacket SetUndoEnabled(uint heroNetId, int count)
    {
        using var writer = ProtocolEncoding.Writer(8, out var stream);
        writer.Write(SpellPackets.Extended312Opcode);
        writer.Write(heroNetId);
        writer.Write(SetUndoEnabled312);
        writer.Write(checked((byte)count));
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    /// <summary>
    /// S2C_SetInventory, the answer to an undo: eight times [item u32][slot u8][count u8][charges u8], then the eight running cooldowns, -1 for
    /// none (3.11 and 3.12 replays). Slot 6 is the map's recall item, slot 7 is empty.
    /// </summary>
    public static PlaintextPacket SetInventory(uint heroNetId, IReadOnlyList<InventorySlot?> items, IReadOnlyList<double> cooldowns, int recallItemId)
    {
        using var writer = ProtocolEncoding.Writer(95, out var stream);
        writer.Write(SpellPackets.Extended312Opcode);
        writer.Write(heroNetId);
        writer.Write(SetInventory312);
        for (var slot = 0; slot < 8; slot++)
        {
            var item = slot < items.Count ? items[slot] : slot == 6 ? new InventorySlot(recallItemId) : null;
            writer.Write(checked((uint)(item?.ItemId ?? 0)));
            writer.Write((byte)slot);
            writer.Write(checked((byte)(item?.Count ?? 0)));
            writer.Write(checked((byte)(item?.Charges ?? 0)));
        }
        for (var slot = 0; slot < 8; slot++)
            writer.Write(slot < items.Count && slot < cooldowns.Count && cooldowns[slot] > 0.0 ? (float)cooldowns[slot] : -1.0f);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    /// <summary>The use answer of an item (<see cref="UseItem"/>).</summary>
    public const byte UseItemOpcode = 0xA8;

    public static PlaintextPacket SetShopEnabled(uint heroNetId, bool enabled)
    {
        using var writer = ProtocolEncoding.Writer(6, out var stream);
        writer.Write(SetShopEnabledOpcode);
        writer.Write(heroNetId);
        writer.Write(enabled);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    public static PlaintextPacket UseItem(
        uint heroNetId,
        int slot,
        int items,
        int charges)
    {
        using var writer = ProtocolEncoding.Writer(8, out var stream);
        writer.Write(UseItemOpcode);
        writer.Write(heroNetId);
        writer.Write((byte)slot);
        writer.Write((byte)items);
        writer.Write((byte)charges);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    public static PlaintextPacket SetItem(
        uint heroNetId,
        int slot,
        uint itemId,
        int count,
        int charges)
    {
        using var writer = ProtocolEncoding.Writer(12, out var stream);
        writer.Write((byte)0x57);
        writer.Write(heroNetId);
        writer.Write((byte)slot);
        writer.Write(itemId);
        writer.Write((byte)count);
        writer.Write((byte)charges);
        writer.Flush();
        return Answer(stream, new LeaguePacketEntityReference(LeaguePacketEntityRole.Hero, heroNetId));
    }

    private static PlaintextPacket Answer(
        MemoryStream stream,
        LeaguePacketEntityReference reference)
    {
        return ProtocolEncoding.Packet(
            LeagueProtocolConstants.CombatChannel,
            ProtocolEncoding.Finish(stream),
            encrypt: true,
            LeaguePacketReliability.Reliable,
            reference.NetId == 0 ? Array.Empty<LeaguePacketEntityReference>() : new[] { reference });
    }

    private static void Require(ReadOnlySpan<byte> payload, byte opcode, int length)
    {
        if (payload.Length != length || payload[0] != opcode)
            throw new ArgumentException($"Expected item packet 0x{opcode:X2} with {length} bytes.", nameof(payload));
    }
}

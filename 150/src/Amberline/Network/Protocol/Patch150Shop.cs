namespace Amberline.Network.Protocol;

/// <summary>
/// 1.0.0.150 wire forms of the shop, ping and chat packets that differ from 1.0.0.132 in meaning, not only in layout (called by
/// <see cref="Patch150Wire"/>).
/// </summary>
public static class Patch150Shop
{
    /// <summary>BuyItemAns bit 6 of the byte at 11 in 150 (RiotZed 4.17 layouts.hpp: ITEMCALLOUT_MASK 0x40).</summary>
    public const byte ItemCalloutBit = 0x40;

    /// <summary>
    /// BuyItemAns (132 0x73, 150 0x6C). 132 [netid][slot @5][item u32 @6][count @10][useOnBought @11] -> 150 [netid][item u32 @5][slot @9]
    /// [count @10][bits @11].
    /// <para>
    /// 132 handler (HeroInventory, 0x880880): places the item (0x880120), then, when @11 is not 0, uses the slot's item spell (spellbook
    /// vfunc +8, slot + 4) and sends RemoveItemReq for the slot itself (0x87f860: opcode 9, 6 bytes, sell bit clear); then it always runs
    /// the purchase callout (0x8802c0, the "BigBuy" chat line the client filters by item and HUD option).
    /// 150 handler (0x921510): places the item (0x920e40, item @5, slot @9, count @10), runs the callout (0x920fc0, "Inventory /
    /// ItemCallout" of GamePermanent.cfg, then the item's own callout flags) only when bit 6 of @11 is set, and has no use-on-buy path at
    /// all: nothing in it uses the item or asks for its removal.
    /// </para>
    /// So an ordinary purchase gets bit 6, the 132 client's unconditional callout. A useOnBought purchase (ShopService: an UsableInStore
    /// item bought with a full inventory, the elixir already applied by the server, item in the temporary slot 7) is not sent: the 150
    /// client would keep the item in slot 7 forever, since it never sends the removal the server waits for. Reconstruction: what the
    /// retail 150 server sent for such a purchase is not recovered (RiotZed 4.17 sends no BuyItemAns for it either, only a UseItemAns on
    /// its own temporary slot 9, which the 150 client cannot take on an empty slot: 0x920d41 asserts "inv.IData").
    /// </summary>
    public static byte[]? BuyItemAnswer(ReadOnlySpan<byte> p)
    {
        if (p.Length < 12) return p.ToArray();
        if (p[11] != 0) return null;
        var output = p.ToArray();
        p.Slice(6, 4).CopyTo(output.AsSpan(5));
        output[9] = p[5];
        output[11] = ItemCalloutBit;
        return output;
    }
}

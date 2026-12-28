using Amberline.Core;
using Amberline.Scripting.BuildingBlocks.Runtime;
using Amberline.Simulation.Items;

namespace Amberline.Simulation.Spells.Bb;

/// <summary>
/// NOT RETAIL, patch 3.12: natives for the item scripts written for Amberline (150/scripts/Items). The 3.12 client ships its item scripts
/// without code, and the shipped building blocks know neither item charges, nor an item that becomes another, nor which copy of a unique
/// passive counts.
/// </summary>
internal sealed partial class BbNativeHandlers
{
    private static readonly HashSet<string> Items312Bound = new(StringComparer.Ordinal)
    {
        "BBSetItemCooldown312", "BBGetItemCooldown312", "BBGetItemCharges312", "BBSetItemCharges312", "BBReplaceItem312",
        "BBIsCountedCopy312", "BBIsNearShop312", "BBKeepNewestWards312", "BBConsumeItem312",
    };

    private bool ExecuteItems312(BbCall call)
    {
        switch (call.Function)
        {
            case "BBSetItemCooldown312": SetItemCooldown312(call); return true;
            case "BBGetItemCooldown312": GetItemCooldown312(call); return true;
            case "BBGetItemCharges312": GetItemCharges312(call); return true;
            case "BBSetItemCharges312": SetItemCharges312(call); return true;
            case "BBReplaceItem312": ReplaceItem312(call); return true;
            case "BBIsCountedCopy312": IsCountedCopy312(call); return true;
            case "BBIsNearShop312": StoreOut(call, "Dest", Unit(call, "UnitVar") is { } unit && ShopService.NearShop(unit)); return true;
            case "BBKeepNewestWards312": KeepNewestWards312(call); return true;
            case "BBConsumeItem312": ConsumeItem312(call); return true;
            default: return false;
        }
    }

    /// <summary>
    /// <c>BBSetItemCooldown312</c>: <c>OwnerVar</c>, <c>Src</c>/<c>SrcVar</c> (seconds) and either <c>SlotNumber</c>/<c>SlotNumberVar</c> (one
    /// inventory slot) or <c>SpellName</c> (every slot whose item has that active, what the shipped actives do with a loop per slot).
    /// <c>Relative = true</c> adds the seconds to the running cooldown. The packet carries the sum, on a ready slot too (Riot's 3.12 replays:
    /// Hextech Gunblade's Reload sends 56.58 after 0.39 of its 60 seconds, and -3.00 while the item is ready); the slot itself stays ready.
    /// </summary>
    private void SetItemCooldown312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { UnitType: UnitType.Hero } hero) return;
        var seconds = hero.CooldownsDisabled ? 0.0 : Sum(call, "Src");
        var relative = Flag(call, "Relative", false);
        // Mastery 724, Artificer: the active's own cooldown only, as its script sets it.
        if (!relative && call.Value("SpellName") is string) seconds = MasteryItemCooldown.Active(_host, hero, seconds);
        foreach (var slot in ItemSlots312(call, hero))
        {
            var running = hero.ItemCooldowns[slot];
            var left = relative ? running + seconds : Math.Max(0.0, seconds);
            hero.ItemCooldowns[slot] = Math.Max(0.0, left);
            Spells.Effects.SendCooldown(hero, slot + InventorySlotStart, left);
        }
    }

    /// <summary><c>BBGetItemCooldown312</c>: <c>Dest</c> = the seconds left on the slot, as <see cref="SetItemCooldown312"/> names it (0: ready).</summary>
    private void GetItemCooldown312(BbCall call)
    {
        var left = 0.0;
        if (Unit(call, "OwnerVar") is { UnitType: UnitType.Hero } hero)
            foreach (var slot in ItemSlots312(call, hero)) left = Math.Max(left, hero.ItemCooldowns[slot]);
        StoreOut(call, "Dest", left);
    }

    private int[] ItemSlots312(BbCall call, Entity hero)
    {
        while (hero.ItemCooldowns.Count < Amberline.Simulation.Inventory.SlotCount) hero.ItemCooldowns.Add(0.0);
        if (call.Value("SpellName") is string spell)
            return Enumerable.Range(0, Amberline.Simulation.Inventory.SlotCount).Where(index => index < hero.Inventory.Count &&
                hero.Inventory[index] is not null && string.Equals(_host.InventorySpellName(hero, index), spell,
                    StringComparison.OrdinalIgnoreCase)).ToArray();
        if (!HasNumber(call, "SlotNumber")) throw new BbRuntimeException($"{call.Function} needs SlotNumber or SpellName");
        return [ItemSlot312(call)];
    }

    private static int ItemSlot312(BbCall call)
    {
        var slot = (int)Sum(call, "SlotNumber");
        if ((uint)slot >= Amberline.Simulation.Inventory.SlotCount)
            throw new BbRuntimeException($"{call.Function}: inventory slot {slot} is out of range");
        return slot;
    }

    /// <summary><c>BBGetItemCharges312</c>: <c>Dest</c> = the charges of the item in <c>SlotNumber</c> of <c>OwnerVar</c>'s inventory.</summary>
    private void GetItemCharges312(BbCall call)
    {
        var hero = Unit(call, "OwnerVar");
        var slot = ItemSlot312(call);
        StoreOut(call, "Dest", (double)(hero is not null && slot < hero.Inventory.Count ? hero.Inventory[slot]?.Charges ?? 0 : 0));
    }

    /// <summary>
    /// <c>BBSetItemCharges312</c> (<c>OwnerVar</c>, <c>SlotNumber</c>, <c>Charges</c>/<c>ChargesVar</c>): Sightstone, Ruby Sightstone and
    /// Crystalline Flask. A change is told to the owner's client (S2C_SetItemCharges, seen on each use and refill in the 3.12 replays).
    /// </summary>
    private void SetItemCharges312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { UnitType: UnitType.Hero } hero) return;
        var slot = ItemSlot312(call);
        var charges = Math.Clamp((int)Sum(call, "Charges"), 0, byte.MaxValue);
        if (slot >= hero.Inventory.Count || hero.Inventory[slot] is not { } held || held.Charges == charges) return;
        var slots = hero.Inventory.ToArray();
        slots[slot] = new InventorySlot(held.ItemId, held.Count, charges, held.State);
        hero.Inventory = slots;
        if (Spells.Effects.IsReferenceReady(hero)) Spells.Effects.SendItemCharges(hero, slot, charges);
    }

    /// <summary>
    /// <c>BBReplaceItem312</c> (<c>OwnerVar</c>, <c>SlotNumber</c>, <c>ItemID</c>): the item of the slot becomes another one in place, for free.
    /// Archangel's Staff and Manamune at +750 mana: the 3.12 replays show the removal of the old item, then the new one in the same slot.
    /// </summary>
    private void ReplaceItem312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { UnitType: UnitType.Hero } hero) return;
        var replace = Spells.ReplaceItem312 ?? throw BbSpellHost.Unbound("BBReplaceItem312 in a match without a shop", "items 3.12");
        if (replace(hero, ItemSlot312(call), (int)Sum(call, "ItemID")) is { } refusal)
            throw new BbRuntimeException($"BBReplaceItem312: {refusal}");
    }

    /// <summary><c>BBConsumeItem312</c> (<c>OwnerVar</c>, <c>SlotNumber</c>): the item of the slot leaves the inventory (Eleisa's Miracle).</summary>
    private void ConsumeItem312(BbCall call)
    {
        if (Unit(call, "OwnerVar") is not { UnitType: UnitType.Hero } hero) return;
        var replace = Spells.ReplaceItem312 ?? throw BbSpellHost.Unbound("BBConsumeItem312 in a match without a shop", "items 3.12");
        if (replace(hero, ItemSlot312(call), 0) is { } refusal) throw new BbRuntimeException($"BBConsumeItem312: {refusal}");
    }

    /// <summary>
    /// <c>BBIsCountedCopy312</c> (<c>OwnerVar</c>, <c>SlotNumber</c>, <c>ItemIDs</c>): <c>Dest</c> = whether this slot is the one that counts for a
    /// unique passive several items share ("[client text]"). The list goes from the item that counts first to the
    /// last; among equal items the lowest slot counts.
    /// </summary>
    private void IsCountedCopy312(BbCall call)
    {
        var slot = ItemSlot312(call);
        var ids = call.Value("ItemIDs") is BbTable table
            ? Enumerable.Range(1, 64).Select(index => table[(double)index]).TakeWhile(id => id is double).Select(id => (int)(double)id!).ToArray()
            : throw new BbRuntimeException("BBIsCountedCopy312 needs the list ItemIDs");
        var counted = false;
        if (Unit(call, "OwnerVar") is { } unit)
        {
            var holder = unit.Inventory;
            foreach (var id in ids)
            {
                var first = Enumerable.Range(0, holder.Count).FirstOrDefault(index => holder[index]?.ItemId == id, -1);
                if (first < 0) continue;
                counted = first == slot;
                break;
            }
        }
        StoreOut(call, "Dest", counted);
    }

    /// <summary>
    /// <c>BBKeepNewestWards312</c> (<c>OwnerVar</c>, <c>BuffName</c>, <c>Maximum</c>): of the living wards that carry <c>BuffName</c> from
    /// <c>OwnerVar</c>, only the <c>Maximum</c> last placed stay, the older ones die; <c>Dest</c> = how many are left. Without <c>Maximum</c> it only
    /// counts. Sightstone: "[client text]" (client tooltip), a further one replaces the oldest (wiki, October 2013).
    /// </summary>
    private void KeepNewestWards312(BbCall call)
    {
        var owner = Unit(call, "OwnerVar");
        var name = call.Value("BuffName") as string ?? throw new BbRuntimeException("BBKeepNewestWards312 has no BuffName");
        var wards = owner is null ? [] : Spells.World.Entities.Values
            .Where(unit => unit.Alive && unit.Buffs.Any(buff => buff.CasterNetId == owner.NetId &&
                string.Equals(buff.Name, name, StringComparison.OrdinalIgnoreCase)))
            .OrderBy(unit => unit.NetId).ToArray();
        var kept = wards.Length;
        if (HasNumber(call, "Maximum"))
            for (var maximum = Math.Max(0, (int)Sum(call, "Maximum")); kept > maximum; kept--)
                Spells.Combat.Kill(wards[wards.Length - kept], 0);
        StoreOut(call, "Dest", (double)kept);
    }
}

using System.Buffers.Binary;
using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Network.Sessions;
using Amberline.Simulation;
using Amberline.Simulation.Combat;

namespace Amberline.Tests;

public static partial class ChampionLiveRegressionChecks
{
    [Check("items-live-map1-purchase-rules")]
    public static void Map1RulesRejectShippedUnpurchasableItemsThroughProductionShop()
    {
        using var match = new Match("Annie", Team.Order);
        var hero = match.Hero(0);
        hero.Position = MapDefinitions.StructureVisionPositions["Fountain_T1"];
        hero.Inventory = Inventory.Empty();
        hero.Gold = 50_000.0;
        var itemCooldowns = hero.ItemCooldowns.ToArray();
        var inventory = hero.Inventory;
        var stats = (hero.MatchStatistics.GoldSpent,
            hero.MatchStatistics.ItemsPurchased,
            hero.MatchStatistics.ConsumablesPurchased);

        bool Shop(byte[] packet) => match.Runtime.Session.DispatchShop(
            new SessionInput(1, 1, match.Runtime.Cipher.Encrypt(packet), packet, true));
        byte[] Buy(int itemId)
        {
            var packet = new byte[9]; packet[0] = 0x88;
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(1), hero.NetId);
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(5), checked((uint)itemId));
            return packet;
        }

        TestAssert.True(Shop([0x61, 0, 0, 0, 0]), "Map1 fountain opens shop");
        match.Clear();
        // 1.0.0.132 LEVELS/Map1/Items.inibin drops 3178 (Ionic Spark) from Map1's unpurchasable list (126 rejected it); it is bought below.
        foreach (var itemId in new[] { 2047, 3180, 3184 })
        {
            TestAssert.False(Shop(Buy(itemId)), $"Map1 rejects unpurchasable item {itemId}");
            TestAssert.True(ReferenceEquals(inventory, hero.Inventory),
                $"rejected Map1 item {itemId} preserves inventory reference");
            TestAssert.Near(50_000.0, hero.Gold, 0.0,
                $"rejected Map1 item {itemId} preserves gold");
            TestAssert.Equal(stats, (hero.MatchStatistics.GoldSpent,
                hero.MatchStatistics.ItemsPurchased,
                hero.MatchStatistics.ConsumablesPurchased));
            TestAssert.Equal(itemCooldowns.Length, hero.ItemCooldowns.Count,
                $"rejected Map1 item {itemId} preserves cooldown slots");
            for (var slot = 0; slot < itemCooldowns.Length; slot++)
                TestAssert.Near(itemCooldowns[slot], hero.ItemCooldowns[slot], 0.0,
                    $"rejected Map1 item {itemId} preserves cooldown {slot}");
            TestAssert.Equal(0, match.Captures[0].Packets.Count,
                $"rejected Map1 item {itemId} emits no mutation packets");
        }

        TestAssert.True(Shop(Buy(1001)), "Map1 allows an ordinary purchasable item");
        TestAssert.True(Shop(Buy(1042)), "Map1 allows a recipe component");
        TestAssert.True(Shop(Buy(3006)), "Map1 allows a valid recipe purchase");
        TestAssert.Equal(3006, hero.Inventory[0]!.ItemId,
            "valid recipe replaces its components atomically");
        TestAssert.True(Shop(Buy(3178)), "Map1 allows Ionic Spark (132 keeps it off Map1's unpurchasable list)");

        match.Runtime.Combat.Kill(hero);
        match.Runtime.Combat.ScheduleRespawn(hero);
        TestAssert.True(Shop(Buy(1011)), "dead Map1 hero can still purchase a valid item");
    }

    // Batch 183 reproductions (the sweep rows 5, 7, 9 and 8). See docs/maintenance/2026-10-24-batch-183-sweep-gameplay.md.
    [Check("items-live-potion-stack-keeps-running-cooldown")]
    public static void StackedPotionKeepsItsRunningCooldown()
    {
        using var match = new Match("Annie", Team.Order);
        var hero = match.Hero(0);
        hero.Position = MapDefinitions.StructureVisionPositions["Fountain_T1"];
        hero.Inventory = Inventory.Empty();
        hero.Gold = 50_000.0;
        hero.Health = hero.MaxHealth * 0.9;
        bool Shop(byte[] packet) => match.Runtime.Session.DispatchShop(
            new SessionInput(1, 1, match.Runtime.Cipher.Encrypt(packet), packet, true));
        byte[] Buy(int itemId)
        {
            var packet = new byte[9]; packet[0] = 0x88;
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(1), hero.NetId);
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(5), checked((uint)itemId));
            return packet;
        }
        hero.Inventory = [new InventorySlot(2003, count: 2), null, null, null, null, null];
        TestAssert.True(match.TryCast(0, 4, hero), "one potion drunk");
        TestAssert.Equal(1, hero.Inventory[0]!.Count, "one potion left in the stack");
        var running = hero.ItemCooldowns[0];
        TestAssert.True(running > 0.5, $"the drink starts the potion cooldown ({running})");
        TestAssert.True(Shop([0x61, 0, 0, 0, 0]), "fountain opens shop");
        TestAssert.True(Shop(Buy(2003)), "a potion bought into the same slot stacks");
        TestAssert.Equal(2, hero.Inventory[0]!.Count, "the purchase stacked");
        TestAssert.Near(running, hero.ItemCooldowns[0], 1e-9, "the stacked slot keeps its own running cooldown");
        TestAssert.False(match.TryCast(0, 4, hero), "the stack cannot be drunk again while the cooldown runs");
    }

    [Check("items-live-312-shop-undo")]
    public static void ShopUndo312()
    {
        using var match = new Match("Annie", Team.Order);
        var hero = match.Hero(0);
        var fountain = MapDefinitions.StructureVisionPositions["Fountain_T1"];
        bool Send(params byte[] tail)
        {
            var packet = new byte[1 + 4 + tail.Length - 1];
            packet[0] = tail[0];
            BinaryPrimitives.WriteUInt32LittleEndian(packet.AsSpan(1), hero.NetId);
            tail.AsSpan(1).CopyTo(packet.AsSpan(5));
            return match.Runtime.Session.DispatchShop(new SessionInput(1, 1, match.Runtime.Cipher.Encrypt(packet), packet, true));
        }
        bool Buy(int item) => Send([0x88, .. BitConverter.GetBytes((uint)item)]);
        bool Sell(int slot) => Send(0x09, (byte)(slot | 0x80));
        bool Undo() => Send(0xFD, 0x0A, 0x01);
        string Bag() => string.Join(",", hero.Inventory.Select(slot => slot is null ? "-" : $"{slot.ItemId}x{slot.Count}"));
        // The undo counts the hero's client was told, and the inventories, since the last read.
        string Told()
        {
            match.Runtime.Delivery.Flush();
            var told = match.Captures[0].Packets.Select(packet => packet.Plaintext.ToArray()).Where(p => p.Length > 7 && p[0] == 0xFB)
                .Select(p => p[5] == 0x0B && p[6] == 1 ? $"{p[7]}" : p[5] == 0x0C && p[6] == 1 ? "inv" : "").Where(text => text.Length > 0);
            var text = string.Join(" ", told);
            match.Clear();
            return text;
        }
        void Reset()
        {
            hero.Position = fountain;
            hero.Inventory = Inventory.Empty();
            hero.Gold = 5000.0;
            match.Clear();
        }

        Reset();
        TestAssert.False(Undo(), "nothing to undo");
        // Components, their recipe, a stack; then everything back, one by one.
        TestAssert.True(Buy(1001) && Buy(1042) && Buy(2003) && Buy(2003) && Buy(3006), "purchases");
        TestAssert.Equal("1 2 3 4 5", Told(), "one more after each purchase");
        TestAssert.Equal("3006x1,-,2003x2,-,-,-", Bag());
        TestAssert.True(Undo(), "the recipe");
        TestAssert.Equal("inv 4", Told(), "the whole inventory, then the count");
        TestAssert.Equal("1001x1,1042x1,2003x2,-,-,-", Bag(), "the components are back in their slots");
        TestAssert.True(Undo(), "one of the stack");
        TestAssert.Equal("1001x1,1042x1,2003x1,-,-,-", Bag());
        TestAssert.True(Send(0x23, 0, 4), "a move inside the inventory");
        TestAssert.True(Undo() && Undo() && Undo(), "the rest, after a move");
        TestAssert.Equal("inv 3 inv 2 inv 1 inv 0", Told());
        TestAssert.Equal("-,-,-,-,-,-", Bag());
        TestAssert.Near(5000.0, hero.Gold, 1e-9, "all the gold");
        TestAssert.Equal((0.0, 0, 0), (hero.MatchStatistics.GoldSpent, hero.MatchStatistics.ItemsPurchased, hero.MatchStatistics.ConsumablesPurchased));
        TestAssert.False(Undo(), "nothing left");

        // A sale: the gold goes, the item comes back with its cooldown.
        Reset();
        hero.Inventory = [new InventorySlot(3157), new InventorySlot(2049, 1, 2), null, null, null, null];
        while (hero.ItemCooldowns.Count < 6) hero.ItemCooldowns.Add(0.0);
        hero.ItemCooldowns[0] = 40.0;
        TestAssert.True(Sell(0) && Sell(1), "two sales");
        TestAssert.Near(0.0, hero.ItemCooldowns[0], 0.0);
        match.Runtime.Delivery.Flush();
        TestAssert.Equal("80 81", string.Join(" ", match.Captures[0].Packets.Select(packet => packet.Plaintext.ToArray()).Where(p => p[0] == 0x0B)
            .Select(p => $"{p[5]:X2}")), "a sale's bit; without it the client's shop keeps the slot empty after the undo");
        match.Clear();
        TestAssert.True(Undo() && Undo(), "both undone");
        TestAssert.Equal("3157x1,2049x1,-,-,-,-", Bag());
        TestAssert.Equal(2, hero.Inventory[1]!.Charges, "the charges");
        TestAssert.Near(40.0, hero.ItemCooldowns[0], 1e-6, "the running cooldown");
        TestAssert.Near(5000.0, hero.Gold, 1e-9);
        match.Runtime.Delivery.Flush();
        var inventory = match.Captures[0].Packets.Select(packet => packet.Plaintext.ToArray()).Last(p => p.Length == 95 && p[0] == 0xFB);
        TestAssert.Equal(3157u, BinaryPrimitives.ReadUInt32LittleEndian(inventory.AsSpan(7)));
        TestAssert.Equal(2001u, BinaryPrimitives.ReadUInt32LittleEndian(inventory.AsSpan(7 + 6 * 7)), "the recall item");
        TestAssert.Near(40.0, BinaryPrimitives.ReadSingleLittleEndian(inventory.AsSpan(0x3F)), 1e-3);
        TestAssert.Near(-1.0, BinaryPrimitives.ReadSingleLittleEndian(inventory.AsSpan(0x43)), 0.0);

        // What ends the history.
        void Ends(string what, Action act)
        {
            Reset();
            TestAssert.True(Buy(1001), what);
            Told();
            act();
            TestAssert.Equal("0", Told(), what);
            hero.Position = fountain;
            TestAssert.False(Undo(), $"{what}: nothing to undo");
            TestAssert.Equal(1001, hero.Inventory[0]!.ItemId);
        }
        Ends("leaving the shop", () => { hero.Position = new Position2(5000.0, 5000.0); match.Runtime.Tick(1.0 / 30.0); });
        Ends("damage taken", () => match.Runtime.SpellCombat.ApplyDamage(match.Hero(1), hero, 10, DamageType.True, DamageSourceKind.Spell));
        Ends("damage dealt", () => match.Runtime.SpellCombat.ApplyDamage(hero, match.Hero(1), 10, DamageType.True, DamageSourceKind.Spell));
        Ends("a summoner spell", () => TestAssert.True(match.TryCast(0, 0, match.Hero(1), summoner: true), "Flash"));
        Ends("a potion", () =>
        {
            hero.Inventory = [hero.Inventory[0], new InventorySlot(2003), null, null, null, null];
            hero.Health = hero.MaxHealth * 0.5;
            TestAssert.True(match.TryCast(0, 5, hero), "the potion");
        });

        // Dead, and through the respawn.
        Reset();
        match.Runtime.Combat.Kill(hero);
        match.Runtime.Combat.ScheduleRespawn(hero);
        TestAssert.True(Buy(1001) && Buy(1004), "dead purchases");
        TestAssert.True(Undo(), "dead undo");
        TestAssert.Equal("1001x1,-,-,-,-,-", Bag());
    }

    [Check("items-live-dead-shopping")]
    public static void DeadShopping()
    {
        foreach (var team in new[] { Team.Order, Team.Chaos })
        {
            using var match = new Match("LeeSin", team);
            var hero = match.Hero(0);
            hero.Inventory = Inventory.Empty();
            hero.Gold = 5000;
            var buy = new byte[9]; buy[0] = 0x88;
            BinaryPrimitives.WriteUInt32LittleEndian(buy.AsSpan(1), hero.NetId);
            BinaryPrimitives.WriteUInt32LittleEndian(buy.AsSpan(5), 1011); // Giant's Belt
            bool Shop(byte[] packet) => match.Runtime.Session.DispatchShop(
                new SessionInput(1, 1, match.Runtime.Cipher.Encrypt(packet), packet, true));

            TestAssert.False(Shop(buy), "living hero cannot buy in mid lane");
            TestAssert.Near(5000, hero.Gold, 0, "rejection preserves gold");
            match.Runtime.Combat.Kill(hero);
            match.Runtime.Combat.ScheduleRespawn(hero);
            match.Runtime.HeroStats.Refresh(hero);
            var deadline = hero.RespawnAt;
            var maximum = hero.MaxHealth;
            TestAssert.True(Shop([0x61, 0, 0, 0, 0]), "dead hero can open shop");
            TestAssert.True(Shop(buy), "dead hero can buy away from fountain");
            TestAssert.Equal(1011, hero.Inventory[0]!.ItemId);
            TestAssert.True(hero.Gold < 5000 && hero.MaxHealth > maximum);
            TestAssert.False(hero.Alive);
            TestAssert.Near(0, hero.Health, 0, "purchase cannot restore corpse health");
            TestAssert.Near(deadline, hero.RespawnAt, 0, "shopping preserves death timer");
            match.Runtime.Delivery.Flush();
            TestAssert.True(match.Captures[0].Packets.Any(packet => Opcode(packet) == 0x73),
                "dead owner receives the purchase packet");

            var afterBuy = hero.Gold;
            var sell = new byte[6]; sell[0] = 0x09; sell[5] = 0x80;
            BinaryPrimitives.WriteUInt32LittleEndian(sell.AsSpan(1), hero.NetId);
            TestAssert.True(Shop(sell), "dead hero can sell");
            TestAssert.True(hero.Inventory[0] is null && hero.Gold > afterBuy);
            TestAssert.Near(0, hero.Health, 0);
            TestAssert.True(Shop(buy));
            TestAssert.True(match.Runtime.Combat.RespawnImmediately(hero));
            TestAssert.Equal(1011, hero.Inventory[0]!.ItemId, "purchase survives respawn");
            TestAssert.Near(hero.MaxHealth, hero.Health, 0);
            hero.Position = new Position2(7000, 7000);
            TestAssert.False(Shop(buy), "respawning restores ordinary shop range restriction");
        }
    }
}

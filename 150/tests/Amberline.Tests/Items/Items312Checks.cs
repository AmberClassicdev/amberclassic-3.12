using System.Buffers.Binary;
using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Network.Replication;
using Amberline.Network.Sessions;
using Amberline.Simulation;
using Amberline.Simulation.Combat;
using Amberline.Simulation.Movement;

namespace Amberline.Tests.Items;

/// <summary>
/// The items of patch 3.12 (150/scripts/Items and the actives and buffs in 150/scripts/Spells), driven through the production match: an item
/// goes into the inventory, the use is the client's own packet. Expected values: the 3.12 client's item text, and Riot's 3.12 replays where the
/// script names them.
/// </summary>
public static class Items312Checks
{
    private static readonly ItemCatalog Catalog = new(GameData.Default.Paths);
    private const double Step = 1.0 / 30.0;

    private sealed class ErrorLog(List<string>? shared) : ISessionLogSink
    {
        public string Label { get; set; } = "";
        public List<string> Records { get; } = shared ?? [];
        public bool Admit(string category, string level) => level == "ERROR";
        public void Write(string category, string level, string message, IReadOnlyDictionary<string, object?>? properties = null)
        {
            if (message == "script.exception")
                Records.Add(Label + " " + string.Join(" ", (properties ?? new Dictionary<string, object?>()).Select(entry => $"{entry.Key}={entry.Value}")));
        }
    }

    private sealed class Silent(List<byte[]>? tape = null) : IReplicationTransport
    {
        public void Send(PlaintextPacket packet)
        {
            if (packet.Plaintext.Length > 0 && packet.Plaintext.Span[0] == 0x8D) tape?.Add(packet.Plaintext.ToArray());
        }
    }

    private sealed class Roll(double value) : IRandomSource
    {
        public double NextDouble() => value;
    }

    /// <summary>Four champions: the holder and an ally (Order), two enemies (Chaos). No armor, no magic resist, 5000 health on the enemies.</summary>
    private sealed class Arena : IDisposable
    {
        private readonly ErrorLog _log;
        private readonly bool _shared;

        public Arena(string holder = "Garen", string enemy = "Orianna", double roll = 0.99, List<string>? failures = null)
        {
            _log = new ErrorLog(failures);
            _shared = failures is not null;
            Runtime = MatchRuntime.CreateProduction(NavigationGrid.LoadDefault(), GameData.Default, readySettleSeconds: 0, random: new Roll(roll), sessionLog: _log,
                roster:
                [
                    new(1, 0, "Holder", holder, Team.Order), new(2, 1, "Ally", "Annie", Team.Order), new(3, 2, "Enemy", enemy, Team.Chaos),
                    new(4, 3, "Second", "Ezreal", Team.Chaos),
                ]);
            Runtime.World.Clock.SetVirtual(0);
            Runtime.Session.CreateWorld();
            for (var id = 1; id <= 4; id++)
            {
                TestAssert.True(Runtime.Session.Authenticate(id, Runtime.Session.BuildKeyCheck((ulong)id)) is not null, "authenticate");
                Runtime.Session.Spawn(id);
                TestAssert.True(Runtime.Session.MarkReady(id), "ready");
                var participant = Runtime.Session.Participants[id - 1];
                Runtime.Delivery.AddObserver(new ReplicationObserver((ulong)id, participant.Team, participant.Hero!.NetId, new Silent(id == 1 ? Effects : null), ready: true, view: participant.View));
            }
            TestAssert.True(Runtime.Session.Start(), "start");
            Position2[] places = [new(7000, 7000), new(7200, 7000), new(7100, 7000), new(12000, 12000)];
            for (var seat = 0; seat < 4; seat++)
            {
                var hero = Hero(seat);
                hero.HeroAutoAcquire = false;
                hero.Position = places[seat];
            }
            Advance(0.5);
        }

        public MatchRuntime Runtime { get; }

        /// <summary>The effect packets the holder's client was sent.</summary>
        public List<byte[]> Effects { get; } = [];
        public string Label { set => _log.Label = value; }
        public Entity Hero(int seat) => Runtime.Session.Participants[seat].Hero!;
        public Entity Holder => Hero(0);
        public Entity Ally => Hero(1);
        public Entity Enemy => Hero(2);
        public Entity Second => Hero(3);

        public Arena Give(params int[] items) => GiveTo(0, items);

        public Arena GiveTo(int seat, params int[] items)
        {
            var slots = new InventorySlot?[Inventory.SlotCount];
            for (var index = 0; index < items.Length; index++)
                slots[index] = new InventorySlot(items[index], 1, ItemCatalog.FullCharges(items[index]));
            Hero(seat).Inventory = slots;
            Runtime.HeroStats.Refresh(Hero(seat), push: false);
            Advance(0.3);
            return this;
        }

        public void Advance(double seconds)
        {
            for (var elapsed = 0.0; elapsed < seconds - 1e-9; elapsed += Step) Runtime.Tick(Step);
        }

        public bool Use(int slot, Entity? target = null, Position2? at = null, int seat = 0)
        {
            var point = at ?? target?.Position ?? Hero(seat).Position;
            var request = new byte[34];
            request[0] = 0xA3;
            request[5] = (byte)((slot + 4) << 1);
            BinaryPrimitives.WriteUInt32LittleEndian(request.AsSpan(1), Hero(seat).NetId);
            BinaryPrimitives.WriteSingleLittleEndian(request.AsSpan(6), (float)point.X);
            BinaryPrimitives.WriteSingleLittleEndian(request.AsSpan(14), (float)point.Z);
            BinaryPrimitives.WriteSingleLittleEndian(request.AsSpan(18), (float)point.X);
            BinaryPrimitives.WriteSingleLittleEndian(request.AsSpan(26), (float)point.Z);
            BinaryPrimitives.WriteUInt32LittleEndian(request.AsSpan(30), target?.NetId ?? 0);
            var accepted = false;
            Runtime.Session.Receive(seat + 1, 1, Runtime.Cipher.Encrypt(request), context => accepted = Runtime.Dependencies.Gameplay(context));
            return accepted;
        }

        /// <summary>The health a hit takes from a unit that has neither armor nor magic resist.</summary>
        public double Hit(Entity from, Entity to, double amount, DamageType type = DamageType.Physical, DamageSourceKind kind = DamageSourceKind.Basic)
        {
            to.Armor = to.SpellBlock = 0;
            var before = to.Health;
            Runtime.Combat.ApplyHit(from.NetId, to.NetId, amount, type, kind);
            return before - to.Health;
        }

        /// <summary>One basic attack that lands (no critical strike), and the health it takes from a target without armor or magic resist.</summary>
        public double Swing(Entity from, Entity to, AttackRolls? rolls = null)
        {
            to.Armor = to.SpellBlock = 0;
            from.AttackCooldown = 0;
            var before = to.Health;
            TestAssert.True(Runtime.Combat.QueueBasicAttack(from, to, rolls ?? new AttackRolls(0.99, 0.99, 0.99)), "the attack starts");
            for (var step = 0; step < 60 && to.Health >= before - 1; step++)
            {
                to.Armor = to.SpellBlock = 0;
                Runtime.Tick(Step);
            }
            Runtime.Spells.CancelOrder(from);
            return before - to.Health;
        }

        public Entity Dummy(Position2 at, Team team = Team.Chaos, double health = 5000)
        {
            var unit = new Entity(Runtime.World.Allocate(UnitType.Minion), EntityKind.Minion, UnitType.Minion, team, at)
            {
                Name = "Dummy", Health = health, MaxHealth = health, Created = true, Visible = true,
            };
            Runtime.World.Register(unit);
            return unit;
        }

        public static bool Has(Entity unit, string buff) => unit.Buffs.Any(item => string.Equals(item.Name, buff, StringComparison.OrdinalIgnoreCase));

        public void Dispose()
        {
            Runtime.World.Clock.UseReal();
            if (!_shared) TestAssert.Equal(0, _log.Records.Count, "no script failed: " + string.Join(" | ", _log.Records.Distinct().Take(6)));
        }
    }

    /// <summary>The items a shop lists on some map, from the loaded client data.</summary>
    private static int[] Sold() => Directory.EnumerateFiles(Catalog.Paths.Data("Items"), "*.inibin")
        .Select(path => int.TryParse(Path.GetFileNameWithoutExtension(path), out var id) ? id : 0)
        .Where(id => id is > 1000 and < 4000 && Catalog.Get(id) is { InStore: true, HasShippedStoreFlag: true }).Order().ToArray();

    [Check("items312.every-sold-item-runs-without-a-script-error")]
    public static void EveryItemRuns()
    {
        var failures = new List<string>();
        foreach (var batch in Sold().Chunk(12))
        {
            using var arena = new Arena(failures: failures);
            foreach (var id in batch)
            {
                arena.Label = $"item {id}";
                foreach (var unit in new[] { arena.Holder, arena.Ally, arena.Enemy }) { unit.MaxHealth = unit.Health = 5000; unit.Mana = unit.MaxMana; }
                arena.Give(id);
                arena.Use(0, arena.Enemy);
                arena.Use(0, arena.Ally);
                arena.Use(0);
                foreach (var kind in new[] { DamageSourceKind.Basic, DamageSourceKind.Spell })
                {
                    arena.Hit(arena.Holder, arena.Enemy, 50, DamageType.Magic, kind);
                    arena.Hit(arena.Enemy, arena.Holder, 50, DamageType.Magic, kind);
                }
                arena.Advance(1.2);
                arena.Runtime.HeroStats.Refresh(arena.Holder, push: false);
            }
            // The last one of the batch is also held through a death.
            arena.Hit(arena.Enemy, arena.Holder, 100000, DamageType.True);
            arena.Advance(1);
        }
        TestAssert.Equal(0, failures.Count, "no script failed: " + string.Join("\n", failures.Distinct().Take(20)));
    }

    /// <summary>Every active: the cooldown its text gives, on its own slot, and none before the use. Hextech Gunblade's own hit takes 3 of its 60 seconds.</summary>
    [Check("items312.active-cooldowns-are-the-client-texts")]
    public static void ActiveCooldowns()
    {
        (int Item, double Seconds, int On)[] actives =
        [
            (2051, 25, 0), (3023, 120, 0), (3040, 120, 0), (3042, 1, 0), (3056, 120, 0), (3069, 60, 0), (3074, 10, 0), (3077, 10, 0), (3090, 90, 0), (3092, 60, 1),
            (3128, 60, 2), (3131, 60, 0), (3139, 90, 0), (3140, 90, 0), (3142, 45, 0), (3143, 60, 0), (3144, 90, 2), (3146, 57, 2), (3153, 90, 2), (3154, 90, 0),
            (3157, 90, 0), (3159, 60, 0), (3180, 90, 0), (3184, 60, 0), (3185, 60, 0), (3187, 60, 0), (3188, 60, 2), (3190, 60, 0), (3222, 180, 1),
        ];
        var wrong = new List<string>();
        foreach (var (item, seconds, on) in actives)
        {
            using var arena = new Arena();
            arena.Give(item);
            var before = arena.Holder.ItemCooldowns[0];
            var used = arena.Use(0, on == 0 ? null : arena.Hero(on));
            arena.Advance(0.5);
            var left = arena.Holder.ItemCooldowns[0];
            if (!used || before != 0.0 || left < seconds - 0.75 || left > seconds) wrong.Add($"{item}: used {used}, before {before:0.##}, {left:0.##} for {seconds:0}");
        }
        TestAssert.Equal(0, wrong.Count, string.Join("; ", wrong));
    }

    /// <summary>Seeds of the scripts' random numbers whose first draw is under 0.2 and over it.</summary>
    private const uint Early = 1, Late = 5000;

    [Check("items312.on-hit-damage-is-the-client-text")]
    public static void OnHitDamage()
    {
        var wrong = new List<string>();
        void Expect(int item, double extra, uint roll = Late)
        {
            using var arena = new Arena();
            arena.Give(item);
            var target = arena.Dummy(new Position2(7100, 7060), health: 1000);
            arena.Advance(0.1);
            arena.Runtime.World.LuaRandom.HoldRand = roll;
            var attack = arena.Holder.AttackDamage;
            var taken = arena.Swing(arena.Holder, target);
            if (Math.Abs(taken - attack - extra) > 0.6) wrong.Add($"{item}: {taken - attack:0.##} for {extra:0.##}");
        }
        Expect(3091, 42);
        Expect(3115, 15 + 0.15 * 60);
        Expect(3153, 50);
        Expect(3185, 0);
        Expect(3185, 200, Early);
        Expect(3159, 200, Early);
        Expect(3106, 0);
        TestAssert.Equal(0, wrong.Count, string.Join("; ", wrong));
    }

    /// <summary>
    /// Wit's End in Riot's 3.11 replays (the item is the same in 3.12): 112 adds of MaladyCounter, type 27, 5 s, and no WitsEnd__tar_itm.troy. That
    /// particle of the client's stub lights the whole screen violet.
    /// </summary>
    [Check("items312.wits-end-draws-nothing-and-shreds")]
    public static void WitsEndDrawsNothing()
    {
        using var arena = new Arena();
        arena.Give(3091);
        var target = arena.Dummy(new Position2(7100, 7060), health: 1000);
        arena.Advance(0.1);
        var seen = new List<string>();
        Amberline.Simulation.Spells.Bb.BbNativeHandlers.EffectCreateTap = create => seen.Add(create.EffectName);
        try { arena.Swing(arena.Holder, target); }
        finally { Amberline.Simulation.Spells.Bb.BbNativeHandlers.EffectCreateTap = null; }
        TestAssert.False(seen.Any(name => name.StartsWith("WitsEnd", StringComparison.OrdinalIgnoreCase)), "the hit draws no particle of the item");
        var shred = target.Buffs.FirstOrDefault(buff => string.Equals(buff.Name, "MaladyCounter", StringComparison.OrdinalIgnoreCase));
        TestAssert.True(shred is not null, "the target holds MaladyCounter");
        TestAssert.Equal(BuffType.Shred, shred!.Type, "the type of Riot's packet");
        TestAssert.True(Arena.Has(arena.Holder, "WitsEndCounter"), "the holder has WitsEndCounter");
    }

    [Check("items312.unique-passives-count-once")]
    public static void UniquePassivesCountOnce()
    {
        using var arena = new Arena();
        double Tenacity(params int[] items) { arena.Give(items); arena.Advance(0.3); return arena.Holder.Hardness; }
        TestAssert.Near(0.35, Tenacity(3111), 1e-9, "Mercury's Treads");
        TestAssert.Near(0.35, Tenacity(3111, 3172, 3170), 1e-9, "three tenacity items");
        TestAssert.Near(0, Tenacity(3006), 1e-9, "none left");

        double Reduction(params int[] items) { arena.Give(items); arena.Advance(0.3); return -arena.Holder.CooldownMod; }
        TestAssert.Near(0.10, Reduction(3067, 3067), 1e-9, "two Kindlegems");
        TestAssert.Near(0.20, Reduction(3067, 3108), 1e-9, "Kindlegem and Fiendish Codex");
        TestAssert.Near(0.20, Reduction(3142, 3071), 1e-9, "two items whose reduction is not unique");

        double Bonus(params int[] items) { arena.Give(items); arena.Advance(0.3); return arena.Holder.AbilityPower; }
        var one = Bonus(1058);
        TestAssert.Near(80, one, 1e-6, "Needlessly Large Rod");
    }

    [Check("items312.tenacity-shortens-an-item-slow")]
    public static void TenacityShortensAnItemSlow()
    {
        double Slow(params int[] boots)
        {
            using var arena = new Arena();
            arena.Give(3153).GiveTo(2, boots);
            TestAssert.True(arena.Use(0, arena.Enemy), "Blade of the Ruined King is used");
            var held = 0;
            for (var step = 0; step < 150; step++)
            {
                arena.Advance(Step);
                if (Arena.Has(arena.Enemy, "ItemSwordOfFeastAndFamine")) held++;
            }
            return held * Step;
        }
        TestAssert.Near(3, Slow(), 0.15, "without tenacity");
        TestAssert.Near(1.95, Slow(3111), 0.15, "with Mercury's Treads (Riot's 3.12 replays: 1.95)");
    }

    [Check("items312.blade-of-the-ruined-king-active")]
    public static void BladeOfTheRuinedKing()
    {
        using var arena = new Arena();
        arena.Give(3153);
        arena.Holder.Health = 100;
        var full = arena.Enemy.Health;
        var share = Math.Max(100, 0.15 * arena.Enemy.MaxHealth) * 100 / (100 + arena.Enemy.Armor);
        TestAssert.True(arena.Use(0, arena.Enemy), "used");
        arena.Advance(1.0);
        TestAssert.Near(full - share, arena.Enemy.Health, 5, "15% of the maximum health, 100 at least, after armor");
        TestAssert.Near(100 + share, arena.Holder.Health, 5, "the holder gets it back");
    }

    [Check("items312.spellblade-once-and-its-wait")]
    public static void Spellblade()
    {
        using var arena = new Arena();
        arena.Give(3057, 3078);
        arena.Holder.SpellRanks[2] = 1;
        arena.Enemy.MaxHealth = arena.Enemy.Health = 5000;
        TestAssert.True(arena.Use(-4 + 2), "an ability is used");
        arena.Advance(4);
        TestAssert.True(Arena.Has(arena.Holder, "Sheen"), "the attack is charged");
        var charged = arena.Swing(arena.Holder, arena.Enemy);
        var plain = arena.Swing(arena.Holder, arena.Enemy);
        TestAssert.Near(2 * GameData.Default.StatsAtLevel(GameData.Default.Champion("Garen"), 1).AttackDamage, charged - plain, 1, "Trinity Force alone: twice the base damage");
        TestAssert.True(arena.Holder.ItemCooldowns[0] > 0 && arena.Holder.ItemCooldowns[1] > 0, "both slots wait");
    }

    [Check("items312.charges-of-the-sightstones")]
    public static void SightstoneCharges()
    {
        using var arena = new Arena();
        arena.Give(2049);
        int Wards() => arena.Runtime.World.Entities.Values.Count(unit => unit.Alive && unit.Buffs.Any(buff => buff.Name == "ItemGhostWard"));
        for (var use = 1; use <= 4; use++)
        {
            TestAssert.True(arena.Use(0, at: new Position2(7000 + 100 * use, 7100)), $"ward {use}");
            arena.Advance(1.5);
            TestAssert.Equal(4 - use, arena.Holder.Inventory[0]!.Charges, "charges left");
            TestAssert.Equal(Math.Min(use, 2), Wards(), "two wards at most");
        }
        TestAssert.False(arena.Use(0, at: new Position2(7100, 7100)), "no charge, no ward");
        arena.Give(2045);
        TestAssert.Equal(5, arena.Holder.Inventory[0]!.Charges, "the ruby holds five");
    }

    [Check("items312.crystalline-flask")]
    public static void Flask()
    {
        using var arena = new Arena();
        arena.Give(2041);
        arena.Holder.MaxHealth = 1000; arena.Holder.Health = 300;
        for (var use = 1; use <= 3; use++) { TestAssert.True(arena.Use(0), $"use {use}"); arena.Advance(1.2); }
        TestAssert.False(arena.Use(0), "three charges");
        TestAssert.Equal(2041, arena.Holder.Inventory[0]!.ItemId, "the flask stays");
    }

    [Check("items312.shields")]
    public static void Shields()
    {
        using (var arena = new Arena())
        {
            arena.Give(3190);
            arena.Holder.Level = 10;
            TestAssert.True(arena.Use(0), "Locket");
            arena.Advance(0.1);
            TestAssert.Near(0, arena.Hit(arena.Enemy, arena.Ally, 149, DamageType.True, DamageSourceKind.Spell), 0.01, "50 + 10 for each of 10 levels on the ally");
            TestAssert.True(arena.Hit(arena.Enemy, arena.Ally, 10, DamageType.True, DamageSourceKind.Spell) > 8, "then it is used up");
        }
        using (var arena = new Arena(holder: "Annie"))
        {
            arena.Give(3155);
            arena.Holder.MaxHealth = arena.Holder.Health = 1000;
            arena.Holder.Health = 400;
            TestAssert.Near(0, arena.Hit(arena.Enemy, arena.Holder, 200, DamageType.Magic, DamageSourceKind.Spell), 0.01, "Hexdrinker takes a hit that would leave less than 30%");
            TestAssert.Near(150, arena.Hit(arena.Enemy, arena.Holder, 200, DamageType.Magic, DamageSourceKind.Spell), 0.5, "250 in all");
        }
    }

    /// <summary>
    /// The use of Tiamat and Ravenous Hydra winds up like the holder's attack (the record's UseAutoattackCastTime; 749 uses in the 3.11 to 3.13 replays): the
    /// blow and the cooldown come at the end of the windup, the holder stands until then and walks on after it.
    /// </summary>
    [Check("items312.tiamat-winds-up-like-the-holders-attack")]
    public static void TiamatWindup()
    {
        var windups = new List<double>();
        foreach (var (item, speed) in new[] { (3077, 0), (3074, 0), (3077, 1043) })
            using (var arena = new Arena())
            {
                if (speed == 0) arena.Give(item);
                else arena.Give(item, speed, speed, speed);
                var windup = Amberline.Simulation.Stats.HeroAttackTimings.For(arena.Holder, GameData.Default).Windup;
                windups.Add(windup);
                arena.Runtime.Spells.HeroOrders!.StartMove(arena.Holder, new Position2(7000, 8000));
                arena.Advance(0.2);
                var health = arena.Enemy.Health;
                TestAssert.True(arena.Use(0), $"{item}");
                var from = arena.Holder.Position;
                var waited = 0.0;
                while (arena.Enemy.Health >= health - 1e-9 && waited < 2.0)
                {
                    TestAssert.True(arena.Holder.ItemCooldowns[0] <= windup + 1e-9, "the cooldown waits for the blow");
                    arena.Advance(Step);
                    waited += Step;
                    if (arena.Enemy.Health >= health - 1e-9) TestAssert.Equal(from, arena.Holder.Position, $"{item}: he stands during the windup");
                }
                TestAssert.True(waited >= windup - 1e-6 && waited <= windup + 2.5 * Step, $"{item}: the blow after {waited:0.000} s, a windup of {windup:0.000}");
                TestAssert.True(arena.Holder.ItemCooldowns[0] is > 9.8 and <= 10.0, $"{item}: ten seconds from the blow ({arena.Holder.ItemCooldowns[0]:0.00})");
                arena.Advance(0.3);
                TestAssert.True(arena.Holder.Position.Z > from.Z + 10.0, $"{item}: he walks on");
            }
        TestAssert.True(windups[2] < windups[0] * 0.75, "attack speed shortens it");
    }

    /// <summary>
    /// Tenacity shortens a stun and leaves a knock-up and a knock-back whole (52 replays of 3.11 to 3.13: Dragon Strike 369 of 370 at 1 s, Rupture 315 of 315).
    /// </summary>
    [Check("items312.tenacity-leaves-knock-ups-whole")]
    public static void TenacityAndKnockUps()
    {
        using var arena = new Arena();
        arena.Give(3111);
        double Lasts(BuffType type)
        {
            TestAssert.True(arena.Runtime.SpellBuffs.Add(arena.Holder, "Probe" + type, type, 1.0, arena.Enemy.NetId, new BuffPayload(), canMitigateDuration: true) is not null, $"{type}");
            return arena.Holder.Buffs.Single(buff => buff.Name == "Probe" + type).ExpiresAt;
        }
        TestAssert.Near(0.65, Lasts(BuffType.Stun), 1e-6, "Mercury's Treads on a stun");
        TestAssert.Near(1.0, Lasts(BuffType.Knockup), 1e-6, "a knock-up");
        TestAssert.Near(1.0, Lasts(BuffType.Knockback), 1e-6, "a knock-back");
    }

    /// <summary>Riot's 3.11 and 3.12 replays: the unit and the bone each effect is bound to, and what it is aimed at.</summary>
    [Check("items312.effects-sit-where-riot-put-them")]
    public static void EffectPlaces()
    {
        static string Seen(Arena arena, string effect)
        {
            arena.Runtime.Delivery.Flush();
            string Unit(uint id) => id == 0 ? "-" : id == arena.Holder.NetId ? "holder" : id == arena.Ally.NetId ? "ally" : id == arena.Enemy.NetId ? "enemy" : "other";
            string[] bones = ["Head", "C_BUFFBONE_GLB_CENTER_LOC", "C_BUFFBONE_GLB_CHEST_LOC", "C_Buffbone_Glb_Layout_Loc", "R_Buffbone_Glb_Foot_Loc",
                "L_Buffbone_Glb_Foot_Loc", "BUFFBONE_GLB_WEAPON_1", "root"];
            return string.Join(" ", arena.Effects.Where(p => BitConverter.ToUInt32(p, 6) == SpellPackets.BuffNameHash(Amberline.Simulation.Spells.Bb.Fx312.WireName(effect))).Select(p =>
            {
                var bone = BitConverter.ToUInt32(p, 16);
                return Unit(BitConverter.ToUInt32(p, 29)) + (bone == 0 ? "" : "@" + (bones.FirstOrDefault(name => SpellPackets.BuffNameHash(name) == bone) ?? "?")) +
                    ">" + Unit(BitConverter.ToUInt32(p, 21)) + ((p[10] & 0x80) != 0 ? "+face" : "");
            }));
        }
        using (var arena = new Arena())
        {
            arena.Give(3190);
            TestAssert.True(arena.Use(0), "Locket");
            arena.Advance(0.2);
            var seen = Seen(arena, "ironstylus_buf.troy").Split(' ');
            TestAssert.True(seen.Order().SequenceEqual(["ally@C_BUFFBONE_GLB_CENTER_LOC>ally", "holder@C_BUFFBONE_GLB_CENTER_LOC>holder"]), string.Join(" ", seen));
        }
        foreach (var (item, effect) in new[] { (3077, "TiamatMelee_itm_active.troy"), (3074, "TiamatMelee_itm_hydra_active.troy") })
            using (var arena = new Arena())
            {
                arena.Give(item);
                TestAssert.True(arena.Use(0), $"{item}");
                arena.Advance(0.6);
                TestAssert.Equal("->-", Seen(arena, effect));
            }
        using (var arena = new Arena(holder: "Annie"))
        {
            arena.Give(3085);
            arena.Advance(0.6);
            TestAssert.Equal("holder@C_Buffbone_Glb_Layout_Loc>holder+face", Seen(arena, "ItemHurricaneAnchor.troy"));
        }
        // Mercurial Scimitar: Summoner_Boost shows when the use takes a debuff off the holder, and not otherwise.
        foreach (var slowed in new[] { true, false })
            using (var arena = new Arena())
            {
                arena.Give(3139);
                arena.GiveTo(2, 3144);
                if (slowed) TestAssert.True(arena.Use(0, arena.Holder, seat: 2), "the enemy's Cutlass");
                arena.Advance(0.1);
                TestAssert.True(arena.Use(0), "Mercurial Scimitar");
                arena.Advance(0.1);
                TestAssert.Equal(slowed, Seen(arena, "Summoner_Boost.troy").Length > 0, $"Summoner_Boost, slowed {slowed}");
                TestAssert.True(Seen(arena, "Summoner_Cast.troy").Length > 0, "Summoner_Cast");
            }
        foreach (var (item, effect) in new[] { (3128, "obj_DeathfireGrasp_debuff.troy"), (3188, "TT_BlackfireTorch.troy") })
            using (var arena = new Arena(holder: "Annie"))
            {
                arena.Give(item);
                TestAssert.True(arena.Use(0, arena.Enemy), $"{item}");
                arena.Advance(1.5);
                TestAssert.Equal("enemy>-", Seen(arena, effect));
            }
        using (var arena = new Arena(holder: "Annie"))
        {
            arena.Give(3151);
            arena.Hit(arena.Holder, arena.Enemy, 50, DamageType.Magic, DamageSourceKind.Spell);
            arena.Advance(0.3);
            TestAssert.Equal("enemy@R_Buffbone_Glb_Foot_Loc>enemy enemy@L_Buffbone_Glb_Foot_Loc>enemy", Seen(arena, "brandblaze_hotfoot.troy"));
        }
        using (var arena = new Arena(holder: "Annie"))
        {
            arena.Give(3042);
            TestAssert.True(arena.Use(0), "Muramana");
            arena.Advance(0.2);
            TestAssert.Equal("holder@BUFFBONE_GLB_WEAPON_1>holder", Seen(arena, "ItemMuramana_Activate.troy"));
        }
        using (var arena = new Arena())
        {
            arena.Give(3068);
            arena.Advance(0.6);
            TestAssert.Equal("holder@C_BUFFBONE_GLB_CHEST_LOC>holder", Seen(arena, "SunfireCape_Aura.troy"));
        }
        using (var arena = new Arena())
        {
            arena.Give(3102);
            arena.Advance(0.6);
            TestAssert.Equal("holder@C_BUFFBONE_GLB_CENTER_LOC>holder", Seen(arena, "bansheesveil_buf.troy"));
        }
        using (var arena = new Arena(holder: "Annie"))
        {
            arena.Give(3146);
            TestAssert.True(arena.Use(0, arena.Enemy), "Gunblade");
            arena.Advance(0.3);
            TestAssert.Equal("holder@root>-", Seen(arena, "hexTech_Gunblade_cas.troy"));
        }
        using (var arena = new Arena())
        {
            arena.Give(3026);
            arena.Advance(0.6);
            arena.Hit(arena.Enemy, arena.Holder, 99999, DamageType.True);
            arena.Advance(5);
            TestAssert.True(arena.Holder.Alive, "revived");
            TestAssert.Equal("holder>holder", Seen(arena, "GuardianAngel_tar.troy"));
        }
    }

    /// <summary>The items whose script is the one Riot shipped with 1.0.0.132: the 3.12 text gives the same figures.</summary>
    [Check("items312.shipped-scripts-keep-their-figures")]
    public static void ShippedScripts()
    {
        foreach (var (item, perStack) in new[] { (3041, 8.0), (3141, 5.0) })
        {
            using var arena = new Arena(holder: "Annie");
            arena.Give(item);
            arena.Advance(1.2);
            double Stat() => item == 3041 ? arena.Holder.AbilityPower : arena.Holder.AttackDamage;
            var before = Stat();
            TestAssert.True(arena.Runtime.Combat.Kill(arena.Enemy, arena.Holder.NetId), "the kill");
            arena.Advance(1.2);
            TestAssert.Near(before + 2 * perStack, Stat(), 0.01, $"{item}: two stacks for a kill");
        }
        using (var arena = new Arena())
        {
            arena.Give(3068);
            arena.Advance(1.0);
            var dummy = arena.Dummy(arena.Holder.Position + new Position2(150, 0));
            arena.Advance(5.0);
            var pulses = (5000 - dummy.Health) / 40;
            TestAssert.True(pulses is > 3.9 and < 6.1 && Math.Abs(pulses - Math.Round(pulses)) < 0.01, $"Sunfire Cape: 40 each second ({5000 - dummy.Health} in 5 s)");
        }
        using (var arena = new Arena(holder: "Annie"))
        {
            arena.Give(1058);
            var rod = arena.Holder.AbilityPower;
            arena.Give(3089);
            arena.Advance(0.3);
            TestAssert.Near((rod - 80 + 120) * 1.3, arena.Holder.AbilityPower, 0.01, "Rabadon's Deathcap: 30% of the whole");
        }
        using (var arena = new Arena())
        {
            arena.Give(1037);
            var plain = arena.Holder.CritMultiplier;
            arena.Give(3031);
            TestAssert.Near(plain + 0.5, arena.Holder.CritMultiplier, 1e-6, "Infinity Edge: 250% instead of 200%");
        }
        using (var arena = new Arena())
        {
            arena.Give(3140);
            arena.GiveTo(2, 3144);
            var speed = arena.Holder.Speed;
            TestAssert.True(arena.Use(0, arena.Holder, seat: 2), "the enemy's Cutlass");
            arena.Advance(0.3);
            TestAssert.True(arena.Holder.Speed < speed - 1, "slowed");
            TestAssert.True(arena.Use(0), "Quicksilver Sash");
            arena.Advance(0.3);
            TestAssert.Near(speed, arena.Holder.Speed, 0.01, "the slow is gone");
        }
        using (var arena = new Arena())
        {
            arena.Give(3157);
            TestAssert.True(arena.Use(0), "Zhonya's Hourglass");
            arena.Advance(2.3);
            TestAssert.Near(0, arena.Hit(arena.Enemy, arena.Holder, 100, DamageType.True, DamageSourceKind.Spell), 1e-6, "invulnerable");
            arena.Advance(0.6);
            TestAssert.Near(100, arena.Hit(arena.Enemy, arena.Holder, 100, DamageType.True, DamageSourceKind.Spell), 1e-6, "2.5 seconds");
        }
    }

    [Check("items312.wards-hide-from-the-enemy")]
    public static void WardsHide()
    {
        foreach (var item in new[] { 2044, 2043, 3154, 2045 })
        {
            using var arena = new Arena();
            arena.Give(item);
            var at = arena.Holder.Position + new Position2(100, 150);
            TestAssert.True(arena.Use(0, at: at), $"{item} is placed");
            arena.Advance(0.5);
            var ward = arena.Runtime.World.Entities.Values.Single(unit => unit.IsWard);
            bool Seen() => arena.Runtime.Session.Participants[2].View.Visible.Contains(ward.NetId);
            TestAssert.True(Seen(), $"{item}: seen when it is placed");
            arena.Advance(2.0);
            TestAssert.False(Seen(), $"{item}: hidden 2.5 seconds later");
        }
    }

    /// <summary>The type byte the client gets with a buff: Riot's 3.12 replays, and its 3.11 ones for SpectralFury and Eleisa's Miracle.</summary>
    [Check("items312.buffs-carry-the-type-of-the-replays")]
    public static void BuffTypes()
    {
        static BuffType Type(Entity unit, string name) => unit.Buffs.Single(buff => buff.Name == name).Type;
        foreach (var (item, buff) in new[] { (2044, "SightWardAudioBuff"), (2045, "SightWardAudioBuff"), (3154, "SightWardAudioBuff"),
            (2043, "VisionWardAudioBuff") })
        {
            using var arena = new Arena();
            arena.Give(item);
            TestAssert.True(arena.Use(0, at: arena.Holder.Position + new Position2(100, 150)), $"{item} is placed");
            arena.Advance(0.5);
            TestAssert.Equal(BuffType.Aura, Type(arena.Runtime.World.Entities.Values.Single(unit => unit.IsWard), buff), $"{item}");
        }
        using (var arena = new Arena())
        {
            arena.Give(3142);
            TestAssert.True(arena.Use(0), "Youmuu's Ghostblade");
            arena.Advance(0.1);
            TestAssert.Equal(BuffType.Haste, Type(arena.Holder, "SpectralFury"), "Youmuu's Ghostblade");
        }
        foreach (var item in new[] { 3010, 3027, 3029 })
        {
            using var arena = new Arena();
            arena.Give(item);
            arena.Holder.Level++;
            arena.Advance(0.5);
            TestAssert.Equal(BuffType.CombatEnhancer, Type(arena.Holder, "CatalystHeal"), $"{item}");
        }
        using (var arena = new Arena())
        {
            arena.Give(3173);
            arena.Holder.Level += 3;
            arena.Advance(0.5);
            TestAssert.Equal(BuffType.CombatEnhancer, Type(arena.Holder, "ItemMiraclePermanentBlessing"), "Eleisa's Miracle");
            TestAssert.True(arena.Holder.Inventory[0] is null, "the item is consumed");
        }
    }

    /// <summary>The outer turret, and the inner one it protects: seen in the real client, the item left the protected turret firing.</summary>
    [Check("items312.ohmwrecker-stops-the-turret")]
    public static void Ohmwrecker()
    {
        for (var rank = 0; rank < 2; rank++)
        {
            using var arena = new Arena();
            arena.Give(3056);
            var turret = arena.Runtime.World.Entities.Values.Where(unit => unit.UnitType == UnitType.Turret && unit.Team == Team.Chaos)
                .OrderBy(unit => Math.Abs(unit.Position.X - 7000) + Math.Abs(unit.Position.Z - 7000)).ElementAt(rank);
            arena.Enemy.Position = arena.Second.Position = new Position2(13900, 14100);
            arena.Holder.Position = turret.Position + new Position2(-500, -300);
            arena.Holder.MaxHealth = arena.Holder.Health = 100000;
            double Lost(double seconds) { var before = arena.Holder.Health; arena.Advance(seconds); return before - arena.Holder.Health; }
            TestAssert.True(Lost(3.0) > 50, $"turret {rank} fires");
            if (rank == 1) turret.Protected = turret.NotTargetableToEnemy = true; // what the level script does from 0:10
            TestAssert.True(arena.Use(0), "Ohmwrecker");
            arena.Advance(0.5);
            TestAssert.True(Arena.Has(turret, "ItemFaithShaker"),
                $"turret {rank} is stopped: " + string.Join(",", turret.Buffs.Select(buff => buff.Name)));
            arena.Advance(0.5);
            TestAssert.True(Lost(1.4) <= 0, $"turret {rank}: no shot while it lasts");
            TestAssert.True(Lost(3.0) > 50, $"turret {rank} fires again after 2.5 seconds");
        }
    }

    /// <summary>Riot's 3.12 replays: the bolts of Jinx burst when they leave with a rocket, within 250 of the unit they hit.</summary>
    [Check("items312.hurricane-bolts-burst-with-the-rockets-of-jinx")]
    public static void HurricaneOnJinx()
    {
        using var arena = new Arena(holder: "Jinx");
        arena.Give(3085);
        var jinx = arena.Holder;
        jinx.Mana = jinx.MaxMana = 1000;
        arena.Second.Position = new Position2(12000, 12000);
        arena.Enemy.Position = jinx.Position + new Position2(500, 0);
        var bolt = arena.Dummy(arena.Enemy.Position + new Position2(0, 300));
        var burst = arena.Dummy(bolt.Position + new Position2(0, 230));
        var far = arena.Dummy(bolt.Position + new Position2(0, 280));
        double[] Swing()
        {
            Entity[] units = [bolt, burst, far];
            foreach (var unit in units) unit.Armor = 0;
            var before = units.Select(unit => unit.Health).ToArray();
            arena.Swing(jinx, arena.Enemy);
            arena.Advance(0.6);
            return units.Select((unit, index) => before[index] - unit.Health).ToArray();
        }
        var minigun = Swing();
        var damage = 10 + jinx.AttackDamage / 2;
        TestAssert.Near(damage, minigun[0], 1, "minigun, the bolt");
        TestAssert.Near(0, minigun[1] + minigun[2], 0.01, "minigun, no burst");
        jinx.SpellRanks[0] = 1;
        TestAssert.True(arena.Use(-4, jinx), "Switcheroo!");
        arena.Advance(1);
        var rocket = Swing();
        TestAssert.Near(damage, rocket[0], 1, "rockets, the bolt");
        TestAssert.Near(damage, rocket[1], 1, "rockets, the burst");
        TestAssert.Near(0, rocket[2], 0.01, "rockets, out of the burst");
    }

    /// <summary>Riot's 3.12 replays: 31 odd counts of 31 keep the lower half.</summary>
    [Check("items312.bloodthirster-keeps-the-lower-half")]
    public static void Bloodthirster()
    {
        using var arena = new Arena();
        arena.Give(3072);
        var bare = arena.Holder.AttackDamage;
        for (var kill = 0; kill < 5; kill++)
            arena.Runtime.Combat.Kill(arena.Dummy(arena.Holder.Position + new Position2(100, 100)), arena.Holder.NetId);
        arena.Advance(0.6);
        TestAssert.Near(bare + 5, arena.Holder.AttackDamage, 0.01, "five kills");
        arena.Runtime.Combat.Kill(arena.Holder, arena.Enemy.NetId);
        arena.Advance(0.6);
        arena.Runtime.Combat.ScheduleRespawn(arena.Holder);
        TestAssert.True(arena.Runtime.Combat.RespawnImmediately(arena.Holder), "back");
        arena.Advance(0.6);
        TestAssert.Near(bare + 2, arena.Holder.AttackDamage, 0.01, "two of five are kept");
    }

    /// <summary>Riot's 3.12 replays: a chain strikes a unit 391 away and leaves those at 401 and more.</summary>
    [Check("items312.statikk-chain-reaches-400")]
    public static void StatikkReach()
    {
        foreach (var (away, struck) in new[] { (390, true), (410, false) })
        {
            using var arena = new Arena(holder: "Annie");
            arena.Give(3087);
            arena.Second.Position = new Position2(12000, 12000);
            var next = arena.Dummy(arena.Enemy.Position + new Position2(0, away));
            for (var step = 0; step < 24; step++)
            {
                arena.Holder.Position = arena.Holder.Position with { X = 7000 + (step % 2 == 0 ? 90 : 0) };
                arena.Advance(0.3);
            }
            var before = next.Health;
            arena.Swing(arena.Holder, arena.Enemy);
            TestAssert.Equal(struck, next.Health < before - 50, $"a unit {away} away");
        }
    }

    [Check("items312.statikk-strikes-each-unit-once")]
    public static void StatikkOnce()
    {
        static void Charge(Arena arena)
        {
            arena.Second.Position = new Position2(12000, 12000);
            arena.Give(3087);
            for (var step = 0; step < 24; step++)
            {
                arena.Holder.Position = arena.Holder.Position with { X = 7000 + (step % 2 == 0 ? 90 : 0) };
                arena.Advance(0.3);
            }
        }

        // A unit alone takes one strike: 100, 200 when the chain is critical.
        foreach (var (draw, strike) in new[] { (0.99, 100), (0.0, 200) })
        {
            using var arena = new Arena(holder: "Annie");
            Charge(arena);
            LuaRollSeam.Next(arena.Runtime.World.LuaRandom, draw);
            TestAssert.Near(50 + strike, arena.Hit(arena.Holder, arena.Enemy, 50), 0.5, $"one strike of {strike} on a unit alone");
        }

        // Six units 300 apart in a line: the first four are struck, once each.
        using var line = new Arena(holder: "Annie");
        var row = Enumerable.Range(1, 5).Select(step => line.Dummy(line.Enemy.Position + new Position2(0, 300 * step))).ToArray();
        Charge(line);
        foreach (var unit in row) unit.Health = unit.MaxHealth;
        LuaRollSeam.Next(line.Runtime.World.LuaRandom, 0.99);
        TestAssert.Near(150, line.Hit(line.Holder, line.Enemy, 50), 0.5, "the first of the line");
        TestAssert.Equal("100 100 100 0 0", string.Join(" ", row.Select(unit => Math.Round(unit.MaxHealth - unit.Health))), "the rest of the line");
    }

    [Check("items312.auras-reach-and-leave")]
    public static void Auras()
    {
        using var arena = new Arena();
        var ally = arena.Ally.AttackDamage;
        arena.Give(3050);
        arena.Advance(1.2);
        TestAssert.Near(ally + 20, arena.Ally.AttackDamage, 0.01, "Zeke's Herald on the ally");
        arena.Ally.Position = new Position2(3000, 3000);
        arena.Advance(4);
        TestAssert.Near(ally, arena.Ally.AttackDamage, 0.01, "gone with the distance");

        var resist = arena.Enemy.SpellBlock;
        arena.Runtime.HeroStats.Refresh(arena.Enemy, push: false);
        resist = arena.Enemy.SpellBlock;
        arena.Give(3001, 3001);
        arena.Advance(1.2);
        TestAssert.Near(resist - 20, arena.Enemy.SpellBlock, 0.01, "Abyssal Scepter, once for two copies");
    }

    [Check("items312.phantom-dancer-walks-through-units")]
    public static void PhantomDancer()
    {
        using var arena = new Arena();
        bool Ghosted() => arena.Holder.AnyBuffOrStatus(buff => buff.Payload.Ghosted);
        TestAssert.False(Ghosted(), "without the item");
        arena.Give(3046); arena.Advance(0.5);
        TestAssert.True(Ghosted(), "with the item");
        arena.Give(1001); arena.Advance(0.5);
        TestAssert.False(Ghosted(), "the item is gone");
    }

    /// <summary>Twin Shadows: two ghosts leave at once for the two nearest enemy champions, however far they are.</summary>
    [Check("items312.twin-shadows-seek-at-any-distance")]
    public static void TwinShadowsDistance()
    {
        using var arena = new Arena();
        arena.Give(3023);
        arena.Enemy.Position = new Position2(4000, 10000);
        arena.Second.Position = new Position2(12000, 12000);
        TestAssert.True(arena.Use(0), "the active is accepted");
        arena.Advance(0.5);
        var ghosts = arena.Runtime.World.Entities.Values.Where(unit => unit.Name == "LesserWraith" && unit.Team == Team.Order).ToList();
        TestAssert.Equal(2, ghosts.Count, "two ghosts");
        var from = ghosts.Select(ghost => ghost.Position).ToList();
        arena.Advance(4);
        for (var index = 0; index < 2; index++)
        {
            var ran = Math.Sqrt(Math.Pow(ghosts[index].Position.X - from[index].X, 2) + Math.Pow(ghosts[index].Position.Z - from[index].Z, 2));
            TestAssert.True(ran > 800, $"ghost {index} runs after its champion ({ran:0})");
        }
        double Gap(Entity a, Entity b) => Math.Sqrt(Math.Pow(a.Position.X - b.Position.X, 2) + Math.Pow(a.Position.Z - b.Position.Z, 2));
        TestAssert.True(ghosts.Any(ghost => Gap(ghost, arena.Enemy) < 4243 - 600), "one ghost goes for the nearest champion");
        TestAssert.True(ghosts.Any(ghost => Gap(ghost, arena.Second) < 7071 - 600), "the other goes for the second one");
        arena.Advance(3);
        TestAssert.True(ghosts.All(ghost => ghost.Health <= 0 || !arena.Runtime.World.Entities.ContainsKey(ghost.NetId)), "the ghosts end after 6 seconds");
    }

    /// <summary>Twin Shadows: a ghost stops on the first enemy champion in its way, so both can end on the same one.</summary>
    [Check("items312.twin-shadows-stop-on-the-first-champion")]
    public static void TwinShadowsFirstTouched()
    {
        using var arena = new Arena();
        arena.Give(3023);
        arena.Enemy.Position = new Position2(7600, 7600);
        arena.Second.Position = new Position2(8400, 8400);
        TestAssert.True(arena.Use(0), "the active is accepted");
        arena.Advance(0.5);
        var ghosts = arena.Runtime.World.Entities.Values.Where(unit => unit.Name == "LesserWraith" && unit.Team == Team.Order).ToList();
        TestAssert.Equal(2, ghosts.Count, "two ghosts");
        var slowed = false;
        for (var step = 0; step < 80; step++)
        {
            arena.Advance(0.05);
            slowed |= arena.Enemy.Buffs.Any(buff => buff.Name == "ItemWraithCollarSlow");
            TestAssert.True(arena.Second.Buffs.All(buff => buff.Name != "ItemWraithCollarSlow"), "the champion behind is not reached");
        }
        TestAssert.True(slowed, "the champion in front is slowed");
        TestAssert.True(ghosts.All(ghost => ghost.Health <= 0 || !arena.Runtime.World.Entities.ContainsKey(ghost.NetId)), "both ghosts ended on it");
    }

    [Check("items312.shurelya-reaches-minions")]
    public static void ShurelyaMinions()
    {
        using var arena = new Arena();
        var minion = arena.Dummy(new Position2(7000, 7300), Team.Order);
        arena.Give(3069);
        TestAssert.True(arena.Use(0), "used");
        arena.Advance(0.1);
        TestAssert.True(Arena.Has(minion, "ShurelyaMinionHaste"), "the allied minion runs");
        TestAssert.True(Arena.Has(arena.Ally, "Haste") && Arena.Has(arena.Holder, "Haste"), "so do the champions");
    }

    // One missile an ally: the slot the script renames for it stays renamed until the item's cast is over.
    [Check("items312.shurelya-with-two-allies")]
    public static void ShurelyaTwoAllies()
    {
        using var arena = new Arena();
        arena.Second.Team = Team.Order;
        arena.Second.Position = new Position2(7000, 7250);
        arena.Give(3069);
        TestAssert.True(arena.Use(0), "used");
        arena.Advance(0.1);
        foreach (var hero in new[] { arena.Holder, arena.Ally, arena.Second })
            TestAssert.True(Arena.Has(hero, "Haste"), $"{hero.ChampionName} runs");
        TestAssert.True(arena.Holder.ItemCooldowns[0] > 50, "the cooldown runs");
        TestAssert.True(arena.Holder.ActiveSpellNames.All(name => name != "ShurelyasSpell"), "the renamed slot is put back");
    }
}

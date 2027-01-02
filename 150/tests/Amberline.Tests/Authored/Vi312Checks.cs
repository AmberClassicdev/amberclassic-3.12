using System.Buffers.Binary;
using Amberline.Core;
using Amberline.Network.Protocol;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Vi (150/scripts), measured in the 3.11 to 3.13 replays: the area of Excessive Force starts at the unit she hits, and Blast Shield starts the
/// timer of her passive icon (mPassiveCooldownEndTime, mPassiveCooldownTotalTime).
/// </summary>
public static class Vi312Checks
{
    // Riot (12 games): every unit within 200 of the target, and a cone from the target, 600 long, 35 degrees each side plus half the unit's
    // width; units hit up to 843 from Vi, none more than 592 from the target.
    [Check("scripting.vi-excessive-force-hits-from-the-target")]
    public static void ExcessiveForceStartsAtTheTarget()
    {
        using var match = new Match("Vi", foeChampion: "Garen");
        match.Ally.Position = new Position2(2000, 2000);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7120, 7000);
        for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = 1;
        match.Foe.MaxHealth = match.Foe.Health = 100000;
        match.Refill();
        var placed = new List<(Entity Unit, Position2 At)>();
        Entity Minion(double x, double z)
        {
            var minion = LaneMinion(match, new Position2(x, z));
            minion.MaxHealth = minion.Health = 100000;
            placed.Add((minion, minion.Position));
            return minion;
        }
        // The minions would walk to Vi: they are put back at every step.
        void Hold()
        {
            foreach (var (unit, at) in placed)
            {
                unit.Position = at;
                unit.Waypoints.Clear();
            }
            match.Foe.Position = new Position2(7120, 7000);
        }
        var behind = Minion(7120 + 450, 7000);          // behind the target: hit before and now
        var past = Minion(7120 + 560, 7060);            // 683 from Vi, 563 from the target: hit now only
        var beside = Minion(7120 - 100, 7150);          // 180 from the target, on Vi's side: hit now only
        var far = Minion(7120 + 700, 7000);             // 700 behind the target: never hit
        var aside = Minion(7120, 7000 + 500);           // 500 to the side of the target: never hit
        Hold();
        TestAssert.True(match.Cast(2), "Excessive Force casts");
        Hold();
        match.Advance(0.05);
        match.Hero.AttackTarget = match.Foe.NetId;
        var start = match.Now;
        for (var time = 0.0; time < 3 && match.Hero.Buffs.Any(buff => buff.HasName("ViE")); time += 0.05)
        {
            Hold();
            match.Advance(0.05);
        }
        match.Hero.AttackTarget = 0;
        TestAssert.False(match.Hero.Buffs.Any(buff => buff.HasName("ViE")), "the punch landed");
        TestAssert.True(match.Foe.Health < match.Foe.MaxHealth, "the target took the punch");
        TestAssert.True(behind.Health < 100000, "a unit behind the target");
        TestAssert.True(past.Health < 100000, "a unit 683 from Vi, 563 behind the target");
        TestAssert.True(beside.Health < 100000, "a unit 180 from the target, toward Vi");
        TestAssert.Equal(100000.0, far.Health, "a unit 700 behind the target");
        TestAssert.Equal(100000.0, aside.Health, "a unit 500 to the side of the target");
        // Blast Shield: the hit on a champion gave the shield and starts its 18 s at level 1.
        TestAssert.True(match.Hero.Buffs.Any(buff => buff.HasName("ViPassiveBuff")), "Blast Shield");
        TestAssert.Equal(18.0, match.Hero.PassiveCooldownTotalTime, "the passive's wait at level 1");
        var end = match.Hero.PassiveCooldownEndTime - start;
        TestAssert.True(end is > 18.0 and < 21.5, $"the passive is ready 18 s after the shield, got {end:0.00} s after the attack order");
    }

    // Riot (3.11 to 3.13): an attack that already hit is stopped at the cast (247 of 296), the punch as the buff goes (621 of 621), and Neon Strike
    // Vi's gloves stop shaking there too (81 of 81 in 3.13).
    [Check("scripting.vi-excessive-force-stops-the-swings-that-landed")]
    public static void ExcessiveForceStopsSwings()
    {
        foreach (var skin in new[] { 0, 1 })
        {
            using var match = new Match("Vi", foeChampion: "Garen");
            match.Learn(1);
            match.Ally.Position = new Position2(2000, 2000);
            match.Hero.Position = new Position2(7000, 7000);
            match.Hero.SkinId = skin;
            match.Foe.Position = new Position2(7120, 7000);
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            match.Refill();
            void Run(Func<bool> until, string what)
            {
                for (var time = 0.0; time < 3 && !until(); time += 0.0324)
                {
                    match.Foe.Position = new Position2(7120, 7000);
                    match.Advance(0.0324);
                }
                TestAssert.True(until(), what);
            }
            match.Hero.AttackTarget = match.Foe.NetId;
            Run(() => match.Foe.Health < match.Foe.MaxHealth, "the first attack lands");
            var stops = match.Log.StopAttacks.Count;
            TestAssert.True(match.Cast(2), "Excessive Force casts");
            match.Advance(0.0324);
            TestAssert.Equal(stops + 1, match.Log.StopAttacks.Count, "the swing that landed is stopped at the cast");
            var clips = match.Log.Animations.Count;
            Run(() => !match.Hero.Buffs.Any(buff => buff.HasName("ViE")), "the punch lands");
            TestAssert.Equal(stops + 2, match.Log.StopAttacks.Count, "the punch is stopped as the buff goes");
            var stopped = match.Log.Animations.Skip(clips).Count(line => line.Contains(" stop ", StringComparison.Ordinal));
            TestAssert.Equal(skin, stopped, "the gloves' clip: " + string.Join(" | ", match.Log.Animations.Skip(clips)));
        }
    }

    // The two fields are LOCAL1 21 and 22 of the 150 and 3.12 heroes; the 132 blocks of the server carry them on 27 and 28.
    [Check("protocol.312-passive-cooldown-replication")]
    public static void PassiveCooldownReachesItsFields()
    {
        var units = new Patch150Units();
        const uint hero = 0x40000001;
        var create = new byte[200];
        create[0] = 0x50;
        BinaryPrimitives.WriteUInt32LittleEndian(create.AsSpan(5), hero);
        Patch150Wire.ToClient(3, create, units);
        var packet = CombatPackets.HeroPassiveCooldown(hero, 154.03f, 18f);
        TestAssert.Equal(27, packet.Plaintext.Length);
        var wire150 = Patch150Wire.ToClient(packet.Channel, packet.Plaintext.Span, units)!;
        TestAssert.Equal((byte)0x02, wire150[10], "LOCAL1");
        TestAssert.Equal(1u << 21 | 1u << 22, BinaryPrimitives.ReadUInt32LittleEndian(wire150.AsSpan(15)), "150 bits 21 and 22");
        TestAssert.Equal(154.03f, BinaryPrimitives.ReadSingleLittleEndian(wire150.AsSpan(19)), "mPassiveCooldownEndTime");
        TestAssert.Equal(18f, BinaryPrimitives.ReadSingleLittleEndian(wire150.AsSpan(23)), "mPassiveCooldownTotalTime");
        var wire = Patch312Wire.From150(packet.Channel, wire150, units)!;
        TestAssert.Equal((byte)0xC4, wire[0]);
        TestAssert.Equal(1u << 21 | 1u << 22, BinaryPrimitives.ReadUInt32LittleEndian(wire.AsSpan(15)), "3.12 bits 21 and 22");
        TestAssert.Equal((byte)8, wire[19], "two whole floats");
        TestAssert.Equal(154.03f, BinaryPrimitives.ReadSingleLittleEndian(wire.AsSpan(20)), "the end, as 3.12 reads it");
        TestAssert.Equal(18f, BinaryPrimitives.ReadSingleLittleEndian(wire.AsSpan(24)), "the length");
    }

    // Riot (3.11 to 3.13): the run's animation stops before the punch starts (77 of 77), and the run leaves its trail at each pass (80 of 80).
    [Check("scripting.vi-assault-and-battery-punches-after-the-run-stops-and-leaves-its-trail")]
    public static void AssaultAndBatteryPunches()
    {
        using var match = new Match("Vi", foeChampion: "Garen");
        match.Learn(1);
        for (var slot = 0; slot < 4; slot++) match.Module.Router!.RunLevelUpSpell(match.Hero, slot);
        match.Ally.Position = new Position2(2000, 2000);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7750, 7000);
        match.Foe.MaxHealth = match.Foe.Health = 100000;
        match.Refill();
        match.Advance(0.3);
        var before = match.Log.Animations.Count;
        TestAssert.True(match.Cast(3, match.Foe), "R casts");
        for (var step = 0; step < 90; step++) match.Advance(0.0324);
        var played = match.Log.Animations.Skip(before).ToList();
        var punch = played.FindIndex(line => line.Contains("Spell4_hit", StringComparison.Ordinal));
        TestAssert.True(punch >= 0, "the punch: " + string.Join(" | ", played));
        var after = played.Skip(punch + 1).ToList();
        // The only stop after the punch is the one that ends the blow itself, one second later.
        TestAssert.Equal(1, after.Count(line => line.Contains("stop", StringComparison.OrdinalIgnoreCase)), "stops after the punch: " + string.Join(" | ", after));
        TestAssert.True(match.Log.EffectCalls.Count(call => call.Name == "Vi_R_ChargedRun_impact.troy") >= 2, "the trail and the blow");
    }


    // Riot (3.11 to 3.13): VI_ArmorShred_Dragon is taken away 4.1 s after the third blow at most; no armor is lost.
    [Check("scripting.vi-denting-blows-effect-on-dragon-goes-after-four-seconds")]
    public static void DentingBlowsOnDragonEnds()
    {
        using var match = new Match("Vi", foeChampion: "Garen");
        match.Learn(1);
        match.Module.Router!.RunLevelUpSpell(match.Hero, 1);
        match.Ally.Position = new Position2(2000, 2000);
        match.Foe.Position = new Position2(3000, 3000);
        match.Hero.Position = new Position2(7000, 7000);
        var dragon = new Entity(match.Runtime.World.Allocate(UnitType.Monster), EntityKind.Neutral, UnitType.Monster, Team.Neutral, new Position2(7150, 7000))
        {
            Name = "Dragon", Health = 100000, MaxHealth = 100000, Created = true, Visible = true,
        };
        match.Runtime.World.Register(dragon);
        match.Log.Name(dragon, "Dragon");
        match.Advance(0.3);
        for (var swing = 0; swing < 3; swing++)
        {
            TestAssert.True(match.Runtime.Combat.QueueBasicAttack(match.Hero, dragon), "attack queued");
            match.Advance(1.6);
        }
        var shred = match.Log.EffectCalls.Where(call => call.Name == "VI_ArmorShred_Dragon.troy").ToList();
        TestAssert.Equal(1, shred.Count, "the effect is created at the third blow: " + string.Join(" | ", match.Log.EffectCalls.Select(call => call.Name)) + " HITS " + string.Join(" | ", match.Log.Hits) + " BUFFS " + string.Join(",", dragon.Buffs.Select(b => b.Name)));
        match.Advance(5);
        TestAssert.True(Buff(dragon, "ViWShredEpic") is null, "the hidden buff ended");
        TestAssert.True(match.Log.Killed.Any(entry => entry.ToString()!.Contains(shred[0].Id.ToString(), StringComparison.Ordinal)),
            "the effect is taken away: " + string.Join(" | ", match.Log.Killed));
    }

    // Riot (3.11 to 3.13): Vault Breaker throws the minions it strikes to where Vi is (548 of 556 that lived).
    [Check("scripting.vi-vault-breaker-throws-the-minions-to-her")]
    public static void VaultBreakerThrowsMinions()
    {
        using var match = new Match("Vi", foeChampion: "Garen");
        match.Learn(1);
        match.Ally.Position = new Position2(2000, 2000);
        match.Foe.Position = new Position2(3000, 3000);
        match.Hero.Position = new Position2(7000, 7000);
        var minion = new Entity(match.Runtime.World.Allocate(UnitType.Monster), EntityKind.Neutral, UnitType.Monster, Team.Neutral, new Position2(7300, 7000))
        {
            Name = "GiantWolf", Health = 100000, MaxHealth = 100000, Created = true, Visible = true,
        };
        match.Runtime.World.Register(minion);
        match.Log.Name(minion, "Wolf");
        minion.MaxHealth = minion.Health = 100000;
        match.Advance(0.3);
        TestAssert.True(match.Cast(0, at: new Position2(7600, 7000)), "Q charges");
        match.Advance(1.0);
        match.Runtime.Spells.UpdateCharge(match.Hero, new Amberline.Network.Protocol.ChargePackets.ChargeUpdate(0, false, true, 7600f, 0f, 7000f));
        var moved = match.Log.Dashes.Count;
        match.Advance(1.5);
        TestAssert.True(match.Log.Dashes.Skip(moved).Any(dash => dash.Unit == minion.NetId),
            "the monster is thrown: " + string.Join(" | ", match.Log.Dashes.Skip(moved)) + " at " + minion.Position);
    }
}

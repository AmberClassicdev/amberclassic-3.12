using System.Buffers.Binary;
using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Network.Protocol;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// NOT RETAIL. The reworked kits of Garen, Karma, Master Yi, Olaf and Sejuani as written for 3.12 (150/scripts). They need the 3.12 game data. Expected numbers
/// are those of the October 2013 wiki, which the client's data and tooltips also carry, and the durations measured in Riot's 3.11 and 3.12 replays.
/// </summary>
public static class Rework312Checks
{
    private static Match Arena(string champion, int rank = 1, double distance = 600.0)
    {
        var match = new Match(champion, foeChampion: "Orianna");
        match.Learn(rank);
        for (var slot = 0; slot < 4; slot++) match.Module.Router!.RunLevelUpSpell(match.Hero, slot);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7000 + distance, 7000);
        match.Foe.SpellBlock = match.Foe.Armor = 0.0;
        match.Foe.Health = match.Foe.MaxHealth = 5000.0;
        match.Advance(0.1);
        return match;
    }

    private static List<(double At, double Dealt, double Raw, string Kind)> Hits(Match match, string victim = "Foe") =>
        HitsOn(match, victim).Where(hit => hit.Raw > 0).ToList();

    private static void Swing(Match match, double seconds = 1.0)
    {
        match.Hero.AttackCooldown = 0.0;
        TestAssert.True(match.Runtime.Combat.QueueBasicAttack(match.Hero, match.Foe), "swing");
        match.Advance(seconds);
    }

    [Check("authored312.reworked-kits-cast-every-spell-without-a-script-failure")]
    public static void EverySpellCasts()
    {
        foreach (var champion in new[] { "Garen", "Karma", "MasterYi", "Olaf", "Sejuani" })
            for (var slot = 0; slot < 4; slot++)
            {
                using var match = Arena(champion, distance: 150.0);
                var ally = champion == "Karma" && slot == 2;
                var self = match.Module.SpellName(match.Hero, slot) is "GarenQ" or "GarenW" or "GarenE" or "Meditate" or "WujuStyle" or "Highlander" or "KarmaMantra"
                    or "OlafFrenziedStrikes" or "OlafRagnarok" or "SejuaniNorthernWinds" or "SejuaniWintersClaw";
                TestAssert.True(match.Cast(slot, ally || self ? match.Hero : match.Foe), $"{champion} casts {match.Module.SpellName(match.Hero, slot)}");
                match.Advance(8.0);
                TestAssert.Equal(0, match.Module.ScriptFailures.Count, $"{champion} slot {slot}: {string.Join(" | ", match.Module.ScriptFailures.Select(f => f.Message))}");
            }
    }

    [Check("authored312.garen-perseverance-stops-for-champion-damage-and-not-for-a-minion")]
    public static void GarenPerseverance()
    {
        using var match = Arena("Garen");
        double Gain()
        {
            match.Hero.Health = match.Hero.MaxHealth * 0.5;
            var before = match.Hero.Health;
            match.Advance(3.0);
            return match.Hero.Health - before;
        }
        var running = Gain();
        TestAssert.True(running > 3 * 0.004 * match.Hero.MaxHealth, $"0.4% of the maximum health a second over his own regeneration ({running:0.0})");
        match.Runtime.Combat.QueueBasicAttack(match.Foe, match.Hero);
        match.Advance(1.5);
        TestAssert.Near(3 * 0.004 * match.Hero.MaxHealth, running - Gain(), 1.5, "a champion's attack stops it");
        match.Advance(8.0);
        TestAssert.Near(running, Gain(), 1.0, "9 s later it runs again");
        // The minion's blows are not lost regeneration: only the steps that raise his health count, and a step with a blow loses at most one tick.
        LaneMinion(match, new Position2(7100, 7000));
        match.Hero.Health = match.Hero.MaxHealth * 0.5;
        var besideMinion = 0.0;
        for (var step = 0; step < 30; step++)
        {
            var before = match.Hero.Health;
            match.Advance(0.1);
            besideMinion += Math.Max(0.0, match.Hero.Health - before);
        }
        TestAssert.Near(running, besideMinion, 2.5, "a minion does not stop it");
    }

    [Check("authored312.garen-decisive-strike-frees-him-hastes-and-silences")]
    public static void GarenDecisiveStrike()
    {
        using var match = Arena("Garen", distance: 150.0);
        var speed = match.Hero.Speed;
        TestAssert.True(match.Runtime.Buffs.AddBuff(match.Hero, "Slow", BuffType.Slow, 5.0, match.Foe.NetId) is not null, "a slow on Garen");
        TestAssert.True(match.Cast(0), "Q accepted");
        match.Advance(0.3);
        TestAssert.True(Buff(match.Hero, "Slow") is null, "the slow is gone");
        // Above 415 a point of speed counts for 0.8.
        TestAssert.Near(415.0 + (speed * 1.35 - 415.0) * 0.8, match.Hero.Speed, 1.0, "35% movement speed");
        Swing(match);
        TestAssert.True(match.Foe.Buffs.Any(b => b.Type == BuffType.Silence), "the hit silences");
        TestAssert.Near(30.0 + 1.4 * match.Hero.AttackDamage, Hits(match)[0].Raw, 1.0, "30 + 140% attack damage at rank one");
    }

    [Check("authored312.garen-courage-shortens-a-disable-by-thirty-percent-once")]
    public static void GarenCourage()
    {
        using var match = Arena("Garen", distance: 150.0);
        TestAssert.True(match.Cast(1), "W accepted");
        match.Advance(0.3);
        // The buff manager asks the holder's script buffs once for each add, whoever makes it, a stacking one included.
        match.Runtime.Buffs.AddBuff(match.Hero, "ProbeStun", BuffType.Stun, 1.0, match.Foe.NetId, canMitigateDuration: false);
        TestAssert.Near(0.7, Buff(match.Hero, "ProbeStun")!.ExpiresAt, 0.05, "a stun");
        var stacked = match.Runtime.Buffs.AddStackingBuff(match.Hero, "ProbeStack", BuffType.Stun, 1.0, match.Foe.NetId, 2, new BuffPayload());
        TestAssert.Near(0.7, stacked!.ExpiresAt, 0.05, "a stacking stun, asked once");
        match.Runtime.Buffs.AddBuff(match.Hero, "ProbeCharm", (BuffType)22, 1.0, match.Foe.NetId, canMitigateDuration: false);
        TestAssert.Near(0.7, Buff(match.Hero, "ProbeCharm")!.ExpiresAt, 0.05, "a charm");
        match.Runtime.Buffs.AddBuff(match.Hero, "ProbeSnare", BuffType.Snare, 1.0, match.Foe.NetId, canMitigateDuration: false);
        TestAssert.Near(0.7, Buff(match.Hero, "ProbeSnare")!.ExpiresAt, 0.05, "a snare, shortened once");
    }

    [Check("authored312.garen-justice-adds-a-share-of-the-missing-health")]
    public static void GarenJustice()
    {
        using var match = Arena("Garen", distance: 200.0);
        match.Foe.Health = 3250.0;
        TestAssert.True(match.Cast(3, match.Foe), "R accepted");
        match.Advance(1.0);
        TestAssert.Near(175.0 + 1750.0 / 3.5, Hits(match)[0].Raw, 3.0, "175 + 1 for each 3.5 missing health at rank one");
    }

    [Check("authored312.olaf-undertow-slows-and-its-pickup-takes-four-and-a-half-seconds-off")]
    public static void OlafUndertow()
    {
        using var match = Arena("Olaf", distance: 500.0);
        TestAssert.True(match.Cast(0, at: new Position2(7500, 7000)), "Q accepted");
        match.Advance(0.2);
        TestAssert.False(match.Runtime.World.TimedVisionBubbles.Any(sight => sight.Radius == 300.0), "no sight before the axe lands");
        var sights = new List<TimedVisionBubble>();
        for (var step = 0; step < 16; step++)
        {
            match.Advance(0.05);
            sights.AddRange(match.Runtime.World.TimedVisionBubbles.Where(sight => sight.Radius == 300.0 && sights.All(seen => seen.BubbleId != sight.BubbleId)));
        }
        TestAssert.Equal(1, sights.Count, "one sight where the axe lands");
        TestAssert.True(sights[0].Team == match.Hero.Team && sights[0].Remaining is > 0.4 and <= 0.5, $"his team's, for half a second ({sights[0]})");
        TestAssert.Near(7550.0, sights[0].Position.X, 5.0, "on the landing point, 50 beyond the click");
        TestAssert.Near(70.0, Hits(match)[0].Raw, 1.0, "70 + 100% bonus attack damage at rank one");
        TestAssert.True(match.Foe.Buffs.Any(b => b.Type == BuffType.Slow), "the foe is slowed");
        var before = match.Hero.SpellCooldowns[0];
        match.Hero.Position = new Position2(7450, 7000);
        match.Advance(0.5);
        TestAssert.Near(before - 0.5 - 4.5, match.Hero.SpellCooldowns[0], 0.3, "the axe picked up");
    }

    [Check("authored312.olaf-ragnarok-takes-crowd-control-off-and-trades-resists-for-damage")]
    public static void OlafRagnarok()
    {
        using var match = Arena("Olaf");
        var (armor, damage) = (match.Hero.Armor, match.Hero.AttackDamage);
        match.Runtime.Buffs.AddBuff(match.Hero, "Stun", BuffType.Stun, 5.0, match.Foe.NetId);
        match.Runtime.Buffs.AddBuff(match.Hero, "Charm", (BuffType)22, 5.0, match.Foe.NetId);
        TestAssert.True(match.Cast(3), "R casts under a stun");
        match.Advance(0.2);
        TestAssert.False(match.Hero.Buffs.Any(b => (int)b.Type == 22), "the charm is gone");
        TestAssert.False(match.Hero.Buffs.Any(b => b.Type == BuffType.Stun), "the stun is gone");
        TestAssert.Near(armor - 10.0, match.Hero.Armor, 0.5, "the passive armor of rank one is lost");
        TestAssert.Near(damage + 40.0, match.Hero.AttackDamage, 0.5, "40 attack damage at rank one");
    }

    [Check("authored312.master-yi-double-strike-is-the-fourth-attack")]
    public static void MasterYiDoubleStrike()
    {
        using var match = Arena("MasterYi", distance: 120.0);
        for (var swing = 1; swing <= 3; swing++) Swing(match);
        TestAssert.Equal(3, Hits(match).Count, "three attacks, three hits");
        Swing(match);
        var hits = Hits(match);
        TestAssert.Equal(5, hits.Count, "the fourth strikes twice");
        TestAssert.Near(hits[3].Raw * 0.5, hits[4].Raw, 0.5, "the second for half the attack damage");
    }

    [Check("authored312.master-yi-double-strike-misses-with-both-hits-while-blinded")]
    public static void MasterYiDoubleStrikeBlinded()
    {
        using var match = Arena("MasterYi", distance: 120.0);
        for (var swing = 1; swing <= 3; swing++) Swing(match);
        var blind = new BuffPayload { MissChance = 1.0 };
        TestAssert.True(match.Runtime.Buffs.AddBuff(match.Hero, "Blind", BuffType.Blind, 3.0, match.Foe.NetId, blind) is not null, "a blind on him");
        Swing(match);
        TestAssert.Equal(3, Hits(match).Count, "neither hit lands (3.10a notes)");
    }

    [Check("authored312.master-yi-alpha-strike-hits-four-and-brings-him-back-to-the-first")]
    public static void MasterYiAlphaStrike()
    {
        using var match = Arena("MasterYi", distance: 400.0);
        var minions = Enumerable.Range(0, 5).Select(i => LaneMinion(match, new Position2(7500 + 40 * i, 7100))).ToList();
        foreach (var minion in minions) minion.Created = true; // announced, or no effect is bound to it
        TestAssert.True(match.Cast(0, match.Foe), "Q accepted");
        match.Advance(2.0);
        var impacts = match.Log.EffectCalls.Where(call => call.Name == "MasterYi_Base_Q_Hit.troy").ToList();
        TestAssert.Equal(4, impacts.Select(call => call.Bind).Distinct().Count(), "an impact on each unit struck");
        TestAssert.Near(impacts[0].At, impacts[^1].At, 0.001, "and all of them at once (3.11 and 3.12 replays)");
        var strikes = Hits(match).Where(hit => hit.Kind != "Basic").ToList(); // he attacks the target once back
        TestAssert.Equal(1, strikes.Count, $"the target is hit once ({string.Join(", ", Hits(match).Select(hit => hit.Kind))})");
        TestAssert.Near(25.0 + match.Hero.AttackDamage, strikes[0].Raw, 1.0, "25 + 100% attack damage at rank one");
        TestAssert.Equal(3, minions.Count(minion => minion.Health < minion.MaxHealth), "and three other units");
        var gap = Math.Sqrt(Math.Pow(match.Hero.Position.X - match.Foe.Position.X, 2) + Math.Pow(match.Hero.Position.Z - match.Foe.Position.Z, 2));
        TestAssert.True(gap < 150.0, $"he is back beside the first unit ({gap:0})");
    }

    [Check("authored312.master-yi-highlander-a-kill-takes-seventy-percent-off-his-basic-cooldowns")]
    public static void MasterYiHighlanderKill()
    {
        using var match = Arena("MasterYi", rank: 3);
        match.Hero.SpellCooldowns[0] = match.Hero.SpellCooldowns[1] = match.Hero.SpellCooldowns[2] = 10.0;
        match.Runtime.Combat.Kill(match.Foe, match.Hero.NetId);
        for (var slot = 0; slot < 3; slot++) TestAssert.Near(3.0, match.Hero.SpellCooldowns[slot], 0.1, $"slot {slot} keeps 30%");
    }

    [Check("authored312.master-yi-the-blade-of-his-chosen-skin-follows-wuju-style")]
    public static void MasterYiChosenBlade()
    {
        foreach (var skin in new[] { 0, 1, 2, 3, 4, 5 })
        {
            using var match = new Match("MasterYi", skin: skin);
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(7400, 7000);
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            string Shown() => string.Join(",", match.Log.EffectCalls.Where(call => call.Name.StartsWith("MasterYi_Skin02_Glow_Sword_", StringComparison.OrdinalIgnoreCase) &&
                !match.Log.Killed.Contains(call.Id)).Select(call => call.Name[27..^5]));
            match.Advance(0.3);
            if (skin != 2)
            {
                match.Hero.SpellRanks[2] = 1;
                match.Advance(0.3);
                TestAssert.Equal("", Shown(), $"skin {skin} has its sword in its mesh");
                continue;
            }
            TestAssert.Equal("Blue", Shown(), "Wuju Style not learned");
            for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = 1;
            match.Refill();
            match.Advance(0.3);
            TestAssert.Equal("Green", Shown(), "ready");
            TestAssert.True(match.Cast(0, match.Foe), "Q accepted");
            var hidden = false;
            for (var step = 0; step < 60; step++)
            {
                match.Advance(0.033);
                hidden |= Shown() == "";
                TestAssert.False(Shown().Contains(','), "never two blades");
            }
            TestAssert.True(hidden, "no blade while Alpha Strike hides him");
            TestAssert.Equal("Green", Shown(), "back with him");
            TestAssert.True(match.Cast(2, match.Hero), "E accepted");
            match.Advance(0.5);
            TestAssert.Equal("Red", Shown(), "active");
            match.Advance(5.5);
            TestAssert.Equal("Blue", Shown(), "on cooldown");
            match.Runtime.Combat.Kill(match.Hero, match.Foe.NetId);
            match.Advance(1.0);
            TestAssert.Equal("Blue", Shown(), "he keeps it when he dies");
            match.Hero.SpellCooldowns[2] = 0.0;
            match.Advance(0.3);
            TestAssert.Equal("Green", Shown(), "and it still follows Wuju Style");
        }
    }

    [Check("authored312.sejuani-arctic-assault-stops-at-the-first-champion")]
    public static void SejuaniArcticAssault()
    {
        using var match = Arena("Sejuani", distance: 400.0);
        TestAssert.True(match.Cast(0, at: new Position2(7650, 7000)), "Q accepted");
        match.Advance(1.5);
        TestAssert.Near(40.0 + 0.04 * 5000.0, Hits(match)[0].Raw, 1.0, "40 + 4% of the maximum health at rank one");
        TestAssert.True(match.Hero.Position.X < 7400.0, $"she stops at the champion (at {match.Hero.Position.X:0})");
        TestAssert.True(Buff(match.Foe, "SejuaniFrost") is not null, "her abilities apply Frost");
        TestAssert.Near(7465.0, match.Foe.Position.X, 6.0, "thrown 65 away from her (3.11 and 3.12 replays)");
    }

    [Check("authored312.sejuani-permafrost-hits-only-units-with-frost-and-removes-it")]
    public static void SejuaniPermafrost()
    {
        using var match = Arena("Sejuani", distance: 120.0);
        var clean = LaneMinion(match, new Position2(7200, 7200));
        Swing(match);
        TestAssert.True(Buff(match.Foe, "SejuaniFrost") is not null, "a basic attack applies Frost");
        var attacks = Hits(match).Count;
        TestAssert.True(match.Cast(2), "E accepted");
        match.Advance(0.5);
        TestAssert.Equal(attacks + 1, Hits(match).Count, "one hit of Permafrost");
        TestAssert.Near(60.0, Hits(match)[^1].Raw, 0.5, "60 at rank one");
        TestAssert.True(Buff(match.Foe, "SejuaniFrost") is null && match.Foe.Buffs.Any(b => b.Type == BuffType.Slow), "Frost becomes a slow");
        TestAssert.Near(clean.MaxHealth, clean.Health, 0.1, "a unit without Frost is not hit");
    }

    [Check("authored312.sejuani-glacial-prison-stuns-on-a-champion-and-slows-at-its-end")]
    public static void SejuaniGlacialPrison()
    {
        using (var match = Arena("Sejuani"))
        {
            TestAssert.True(match.Cast(3, at: match.Foe.Position), "R accepted");
            match.Advance(0.1);
            TestAssert.True(match.Runtime.World.TimedVisionBubbles.Any(sight => sight.Radius == 30.0 && sight.AnchorNetId == match.Hero.NetId &&
                sight.Team == match.Hero.Team && sight.Remaining is > 0.8 and <= 1.0), "a sight of 30 on her for 1 s as she casts");
            match.Advance(0.9);
            TestAssert.Near(150.0, Hits(match)[0].Raw, 0.5, "150 at rank one");
            TestAssert.True(match.Foe.Buffs.Any(b => b.Type == BuffType.Stun), "the champion is stunned");
        }
        using (var match = Arena("Sejuani", distance: 1100.0))
        {
            match.Foe.Position = new Position2(8100, 7300);
            TestAssert.True(match.Cast(3, at: new Position2(7600, 7000)), "R accepted");
            match.Advance(1.4);
            TestAssert.True(match.Foe.Buffs.Any(b => b.Type == BuffType.Slow) && match.Foe.Buffs.All(b => b.Type != BuffType.Stun), "at its end it slows");
        }
    }

    [Check("authored312.sejuani-glacial-prison-breaks-even-when-she-dies-on-its-way")]
    public static void SejuaniGlacialPrisonAfterHerDeath()
    {
        using var match = Arena("Sejuani", distance: 950.0);
        TestAssert.True(match.Cast(3, at: match.Foe.Position), "R accepted");
        match.Advance(0.4);
        TestAssert.Equal(0, Hits(match).Count, "the bola still flies");
        match.Runtime.Combat.Kill(match.Hero, match.Foe.NetId);
        match.Advance(1.0);
        TestAssert.Near(150.0, Hits(match)[0].Raw, 0.5, "the damage");
        TestAssert.True(match.Foe.Buffs.Any(b => b.Type == BuffType.Stun), "the stun (1.0.0.133 notes)");
    }

    [Check("authored312.karma-inner-flame-bursts-and-gathering-fire-shortens-mantra")]
    public static void KarmaInnerFlame()
    {
        using var match = Arena("Karma");
        match.Hero.SpellCooldowns[3] = 20.0;
        TestAssert.True(match.Cast(0, at: match.Foe.Position), "Q accepted");
        match.Advance(1.0);
        TestAssert.Near(80.0, Hits(match)[0].Raw, 0.5, "80 at rank one");
        TestAssert.True(Buff(match.Foe, "KarmaQMissileSlow") is not null, "a slow");
        TestAssert.Near(20.0 - 1.0 - 2.0, match.Hero.SpellCooldowns[3], 0.2, "2 s off Mantra's cooldown");
    }

    [Check("authored312.karma-soulflare-erupts-after-a-second-and-a-half")]
    public static void KarmaSoulflare()
    {
        using var match = Arena("Karma");
        TestAssert.True(match.Cast(3), "Mantra accepted");
        match.Advance(0.1);
        TestAssert.True(match.Cast(0, at: match.Foe.Position), "Q accepted");
        match.Advance(3.0);
        var hits = Hits(match);
        TestAssert.Equal(2, hits.Count, "the burst and the eruption");
        TestAssert.Near(105.0, hits[0].Raw, 0.5, "80 + 25 at rank one");
        TestAssert.Near(50.0, hits[1].Raw, 0.5, "50 at rank one");
        TestAssert.True(hits[1].At - hits[0].At is >= 1.5 and <= 1.8, "1.5 to 1.8 s later (Riot 1.50 to 1.73)");
        TestAssert.True(Buff(match.Hero, "KarmaMantra") is null, "Mantra is used");
    }

    [Check("authored312.karma-soulflare-burns-under-the-unit-it-struck")]
    public static void KarmaSoulflareUnderTheTarget()
    {
        using var match = Arena("Karma");
        match.Foe.Position = new Position2(7600, 7060);
        // 230 behind the target: in the circle of 250 under the target, out of one where the missile stopped.
        var behind = LaneMinion(match, new Position2(7830, 7060));
        TestAssert.True(match.Cast(3), "Mantra accepted");
        match.Advance(0.1);
        TestAssert.True(match.Cast(0, at: new Position2(7600, 7000)), "Q accepted");
        match.Advance(1.0);
        TestAssert.Equal(1, Hits(match).Count, "the burst on the target");
        TestAssert.True(behind.Health < behind.MaxHealth, "and on the unit behind it (3.7 notes)");
    }

    [Check("authored312.karma-focused-resolve-roots-unless-the-link-breaks")]
    public static void KarmaFocusedResolve()
    {
        using (var match = Arena("Karma"))
        {
            var wire = Observe(match, match.Hero.Team, match.Hero);
            TestAssert.True(match.Cast(1, match.Foe), "W accepted");
            match.Advance(2.7);
            match.Runtime.Delivery.Flush();
            TestAssert.Equal(3, Hits(match).Count, "three parts");
            TestAssert.Near(60.0, Hits(match).Sum(hit => hit.Raw), 0.5, "60 in all at rank one");
            TestAssert.True(Buff(match.Foe, "KarmaSpiritBindRoot") is not null, "the root");
            var opcode = SpawnPackets.AddUnitPerceptionBubble(0, 0f, 0f, 0).Plaintext.Span[0];
            var sights = wire.Packets.Select(item => item.Packet.Plaintext).Where(packet => packet.Span[0] == opcode)
                .Select(packet => (Radius: BinaryPrimitives.ReadSingleLittleEndian(packet.Span[13..]), Unit: BinaryPrimitives.ReadUInt32LittleEndian(packet.Span[17..]),
                    Life: BinaryPrimitives.ReadSingleLittleEndian(packet.Span[21..]))).ToList();
            TestAssert.True(sights.Any(sight => sight is { Radius: 400f, Life: 3f } && sight.Unit == match.Foe.NetId),
                $"her team sees around the rooted unit, 400 for 3 s ({string.Join(", ", sights)})");
        }
        using (var match = Arena("Karma"))
        {
            TestAssert.True(match.Cast(1, match.Foe), "W accepted");
            match.Advance(1.0);
            match.Foe.Position = new Position2(7900, 7000);
            match.Advance(2.0);
            TestAssert.True(Hits(match).Count < 3 && Buff(match.Foe, "KarmaSpiritBindRoot") is null, "beyond 825 the link breaks");
        }
    }

    [Check("authored312.karma-defiance-shields-allies-and-hurts-enemies-around-the-target")]
    public static void KarmaDefiance()
    {
        using var match = Arena("Karma", distance: 700.0);
        match.Ally.Position = new Position2(7300, 7000);
        TestAssert.True(match.Cast(3), "Mantra accepted");
        match.Advance(0.1);
        TestAssert.True(match.Cast(2, match.Ally), "E accepted");
        match.Advance(0.2);
        TestAssert.True(Buff(match.Ally, "KarmaSolKimShield") is not null, "the target's shield");
        TestAssert.True(Buff(match.Hero, "KarmaSolKimShieldLocket") is not null, "Karma's, half of the damage");
        TestAssert.Near(60.0, Hits(match)[0].Raw, 0.5, "60 at rank one");
    }

    /// <summary>Riot's replays of 3.11 and 3.12: the burst 50 before the centre of the unit struck, on the missile's path (99 bursts); the missile's 1050 at
    /// every rank (161 of 161).</summary>
    [Check("authored312.karma-inner-flame-bursts-on-its-path-and-flies-1050-at-every-rank")]
    public static void KarmaInnerFlamePlace()
    {
        foreach (var rank in new[] { 1, 5 })
        {
            using var match = Arena("Karma", rank, 1020.0);
            match.Foe.Position = new Position2(8020, 7040);
            TestAssert.True(match.Cast(0, at: new Position2(8020, 7000)), "Q accepted");
            match.Advance(1.2);
            var burst = match.Log.EffectCalls.Where(call => call.Name.Equals("tempkarma_Q_Explosion.troy", StringComparison.OrdinalIgnoreCase)).ToList();
            TestAssert.Equal(1, burst.Count, $"rank {rank}: a unit 1020 away is struck");
            TestAssert.Near(7970.0, burst[0].Source!.Value.X, 2.0, "50 before its centre");
            TestAssert.Near(7000.0, burst[0].Source!.Value.Z, 2.0, "on the path");
        }
    }

    /// <summary>The three Defiances of a 3.13 replay: one wave where the target was, one that goes with Karma.</summary>
    [Check("authored312.karma-defiance-draws-a-wave-on-the-target-and-one-on-karma")]
    public static void KarmaDefianceWaves()
    {
        foreach (var self in new[] { false, true })
        {
            using var match = Arena("Karma", distance: 700.0);
            match.Ally.Position = new Position2(7300, 7000);
            TestAssert.True(match.Cast(3), "Mantra accepted");
            match.Advance(0.1);
            TestAssert.True(match.Cast(2, self ? match.Hero : match.Ally), "E accepted");
            match.Advance(0.2);
            var waves = match.Log.EffectCalls.Where(call => call.Name.Equals("tempkarma_soulshield_buf_mantra.troy", StringComparison.OrdinalIgnoreCase)).ToList();
            TestAssert.Equal(2, waves.Count, "two waves");
            TestAssert.Equal(match.Hero.NetId, waves[0].Bind, "one goes with Karma");
            TestAssert.Equal(0u, waves[1].Bind, "one stays");
            TestAssert.Near(self ? 7000.0 : 7300.0, waves[1].Source!.Value.X, 2.0, "where the target was");
        }
    }
}

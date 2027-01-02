using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Network.Replication;
using Amberline.Simulation;
using Amberline.Core.Buffs;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// NOT RETAIL. The ten champions 3.12 has and 1.0.0.150 does not, as written in 150/scripts. Expected numbers are read from the player's spell data, as the
/// scripts read them; the others are quoted, with their source, in the scripts.
/// </summary>
public static class NewChampions312Checks
{
    private static double Effect(string spell, int effect, int rank = 1) => GameData.Default.Spell(spell, 3).EffectNumber(effect, rank);
    private static double Ratio(string spell) => GameData.Default.Spell(spell, 5).Coefficient;

    private static Match Arena(string champion, double foeAt = 7400)
    {
        var match = new Match(champion, foeChampion: "Orianna");
        match.Learn(1);
        for (var slot = 0; slot < 4; slot++) match.Module.Router!.RunLevelUpSpell(match.Hero, slot);
        match.Hero.Position = new Position2(7000, 7000);
        Bare(match.Foe, foeAt);
        match.Advance(0.3);
        return match;
    }

    private static void Bare(Entity foe, double x)
    {
        foe.Position = new Position2(x, 7000);
        foe.Armor = 0.0;
        foe.SpellBlock = 0.0;
    }

    private static List<double> SpellHits(Match match, string victim = "Foe") =>
        HitsOn(match, victim).Where(hit => hit.Kind.StartsWith("Spell")).Select(hit => hit.Raw).ToList();

    private static void HasBuff(Entity unit, string name, bool expected = true) =>
        TestAssert.True(Buff(unit, name) is not null == expected, $"{name} {(expected ? "expected" : "not expected")} ({Names(unit)})");

    private static void Attack(Match match, Entity target, double seconds = 1.0)
    {
        TestAssert.True(match.Runtime.Combat.QueueBasicAttack(match.Hero, target), "attack queued");
        match.Advance(seconds);
    }

    [Check("authored312.zed-razor-shuriken-hits-the-second-enemy-for-less")]
    public static void ZedQ()
    {
        using var match = Arena("Zed");
        var first = Enemy(match, "First", new Position2(7200, 7000));
        first.Armor = 0;
        TestAssert.True(match.Cast(0, at: new Position2(8000, 7000)), "Q casts");
        match.Advance(1.2);
        TestAssert.Near(Effect("ZedShuriken", 1), SpellHits(match, "First").Single(), 0.05, "the first enemy takes Effect1");
        TestAssert.Near(Effect("ZedShuriken", 1) * 0.6, SpellHits(match).Single(), 0.05, "the next one 60 percent");
    }

    [Check("authored312.zed-living-shadow-copies-the-shuriken-and-is-a-place-to-swap-to")]
    public static void ZedW()
    {
        using var match = Arena("Zed", 7300);
        TestAssert.True(match.Cast(1, at: new Position2(7000, 7300)), "W casts");
        match.Advance(0.5);
        var shadow = match.Runtime.World.Entities.Values.First(unit => unit.StatCharacterName == "ZedShadow");
        TestAssert.Near(700, Amberline.Network.Replication.VisibilityRules.TerrainVisionRange(shadow), 0.5, "the shadow sees 700 (V3.07)");
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(1.2);
        TestAssert.Equal(2, SpellHits(match).Count, "his shuriken and the shadow's");
        TestAssert.True(match.Cast(1), "W again");
        match.Advance(0.3);
        TestAssert.Near(7400, match.Hero.Position.Z, 60, "he takes the shadow's place, 400 away for a click at 300");
    }

    // Riot: the mark comes 0.68 to 0.88 s after the cast, however short the dash (76 casts of 3.11 and 3.12).
    [Check("authored312.zed-death-mark-lands-as-late-as-in-the-replays")]
    public static void ZedMark()
    {
        foreach (var x in new[] { 7200.0, 7600.0 })
        {
            using var match = Arena("Zed", x);
            var start = match.Now;
            TestAssert.True(match.Cast(3, match.Foe), "R casts");
            while (Buff(match.Foe, "ZedUltExecute") is null && match.Now - start < 2) match.Advance(1.0 / 30.0);
            TestAssert.True(match.Now - start is >= 0.67 and <= 0.9, $"from {x - 7000:0} away: marked after {match.Now - start:0.00} s");
        }
    }

    // Riot: every dash of Death Mark carries a travel time of 0.35 s (76 of 76), and leaves Zed about 170 from the target, one that runs included; from
    // closer than that he backs off.
    [Check("authored312.zed-death-mark-dash-ends-in-its-time-whatever-the-target-does")]
    public static void ZedDash()
    {
        foreach (var (x, run) in new[] { (7060.0, true), (7060.0, false), (7180.0, true), (7180.0, false), (7280.0, true), (7600.0, true), (7600.0, false) })
        {
            using var match = Arena("Zed", x);
            var wire = Observe(match, Team.Order, match.Hero);
            var what = $"from {x - 7000:0} away, the target {(run ? "running" : "standing")}";
            var start = match.Now;
            TestAssert.True(match.Cast(3, match.Foe), $"{what}: R casts");
            var seen = false;
            var from = 0.0;
            while (match.Now - start < 2)
            {
                // The target runs straight away from him at 400 units a second.
                if (run) match.Foe.Position = new Position2(x + 400.0 * (match.Now - start), 7000);
                match.Advance(1.0 / 30.0);
                if (match.Hero.ForcedMove is { Completed: false })
                {
                    if (!seen) from = match.Now;
                    seen = true;
                }
                else if (seen) break;
            }
            TestAssert.True(seen, $"{what}: he dashes");
            TestAssert.True(match.Now - from <= 0.4, $"{what}: the dash took {match.Now - from:0.00} s");
            TestAssert.Near(170, match.Foe.Position.X - match.Hero.Position.X, 30, $"{what}: the gap he ends at");
            // The 0x68 of the internal layout: net id @15, speed data @19, its followed unit at +17 and its travel time at +29.
            var dash = wire.Packets.Select(sent => sent.Packet.Plaintext.ToArray()).Single(p => p[0] == VisionPackets.DashOpcode &&
                BitConverter.ToUInt32(p, 15) == match.Hero.NetId);
            TestAssert.Equal(match.Foe.NetId, BitConverter.ToUInt32(dash, 19 + 17), $"{what}: the followed unit");
            TestAssert.Near(0.35, BitConverter.ToSingle(dash, 19 + 29), 1e-6, $"{what}: the travel time sent");
            // As the 3.12 client reads it (0x63): a one-byte entry header @11, net id @12, speed data @16.
            var sent312 = Patch312Wire.ToClient(LeagueProtocolConstants.LowPriorityChannel, dash)!;
            TestAssert.Equal(0x63, (int)sent312[0], $"{what}: the 3.12 packet");
            TestAssert.Near(0.35, BitConverter.ToSingle(sent312, 16 + 29), 1e-6, $"{what}: its travel time");
        }
    }

    // The last castable bit of a slot sent to the player: set 0 of the internal 0xCD block, mCanCastBits1 at bit 1 (after mGold).
    private static bool? CastableBit(WireCapture wire, Entity hero, int slot)
    {
        bool? open = null;
        foreach (var p in wire.Packets.Select(sent => sent.Packet.Plaintext.ToArray()))
        {
            if (p.Length < 23 || p[0] != 0xCD || (p[10] & 1) == 0 || BitConverter.ToUInt32(p, 11) != hero.NetId) continue;
            var mask = BitConverter.ToUInt32(p, 15);
            if ((mask & 2) != 0) open = (BitConverter.ToUInt32(p, (mask & 1) != 0 ? 23 : 19) >> slot & 1) != 0;
        }
        return open;
    }

    // Three 3.12 replays: the R slot's bit is clear until the shadow stands (22 ults of 22, open 1.04 to 1.22 s after the cast), and either shadow's
    // slot is clear while Zed is more than about 1130 from it. The client refuses a press by that bit, so it has to change with the shadow.
    [Check("authored312.zed-swaps-are-open-only-while-the-shadow-is-in-reach")]
    public static void ZedSwapReach()
    {
        foreach (var slot in new[] { 3, 1 })
        {
            using var match = Arena("Zed", 7400);
            var wire = Observe(match, Team.Order, match.Hero);
            var start = match.Now;
            TestAssert.True(slot == 3 ? match.Cast(3, match.Foe) : match.Cast(1, at: new Position2(7000, 7500)), $"slot {slot}: cast");
            if (slot == 3)
            {
                match.Advance(0.9);
                TestAssert.True(CastableBit(wire, match.Hero, 3) is false, "clear while the shadow is on its way");
                while (CastableBit(wire, match.Hero, 3) is false && match.Now - start < 2) match.Advance(1.0 / 30.0);
                TestAssert.True(match.Now - start is >= 1.0 and <= 1.25, $"open {match.Now - start:0.00} s after the cast");
            }
            else match.Advance(1.0);
            var shadow = match.Runtime.World.Entities.Values.First(unit => Buff(unit, slot == 3 ? "ZedRShadowBuff" : "ZedWShadowBuff") is not null).Position;
            foreach (var (away, open) in new[] { (1100.0, true), (1200.0, false), (1100.0, true) })
            {
                match.Hero.Position = new Position2(shadow.X - away, shadow.Z);
                match.Advance(0.15);
                TestAssert.Equal(open, CastableBit(wire, match.Hero, slot) ?? true, $"slot {slot}: the bit {away:0} away");
                TestAssert.Equal(open, match.CanCast(slot).Allowed, $"slot {slot}: a press {away:0} away");
            }
        }
    }

    // Pressed before the shadow stands, the second cast found nothing to trade with and still put its cooldown on the slot: the swap was lost.
    [Check("authored312.zed-death-mark-second-press-is-never-lost")]
    public static void ZedSwaps()
    {
        foreach (var (what, first, every, dies) in new[]
                 { ("one early press, one later", 0.9, 1.1, false), ("pressed all along", 0.1, 0.1, false), ("one later press", 2.0, 9.0, false), ("the target dead since", 2.0, 9.0, true) })
        {
            using var match = Arena("Zed", 7400);
            var start = match.Now;
            TestAssert.True(match.Cast(3, match.Foe), $"{what}: R casts");
            var next = first;
            var swapped = 0.0;
            while (match.Now - start < 3 && swapped == 0)
            {
                match.Advance(1.0 / 30.0);
                if (dies && match.Foe.Alive && match.Now - start > 1.2) match.Runtime.Combat.ApplyHit(match.Hero.NetId, match.Foe.NetId, 100000.0);
                if (match.Now - start < next) continue;
                next += every;
                var from = match.Hero.Position;
                var taken = match.Cast(3);
                match.Advance(1.0 / 30.0);
                if (match.Module.SpellName(match.Hero, 3) == "ZedUlt")
                {
                    swapped = match.Now - start;
                    TestAssert.True(Math.Abs(from.X - match.Hero.Position.X) > 200, $"{what}: he takes the shadow's place");
                }
                else TestAssert.False(taken, $"{what}: a press at {match.Now - start:0.00} s with no shadow to go to is refused");
            }
            TestAssert.True(swapped > 0, $"{what}: he swaps");
            TestAssert.True(match.Hero.SpellCooldowns[3] > 30, $"{what}: Death Mark's own cooldown is back ({match.Hero.SpellCooldowns[3]:0.0})");
            if (dies) TestAssert.False(match.Foe.Alive, $"{what}: it died");
        }
    }

    // Mission.inibin names the recall item by mode: 2005 (OdinRecall) in ODIN, 2007, which has no spell, in ARAM.
    [Check("authored312.recall-item-of-each-map", Serial = true)]
    public static void RecallItems()
    {
        GameMaps.AramMatch = true;
        try
        {
            foreach (var (map, item, spell) in new[] { (GameMaps.Normal, 2001, "Recall"), (GameMaps.CrystalScar, 2005, "OdinRecall"), (GameMaps.HowlingAbyss, 2007, (string?)null) })
            {
                var data = new GameData(GameDataPaths.Default.ForMap(map));
                TestAssert.Equal(item, data.ExtraSummonerItemId, $"map {map}: the item");
                TestAssert.Equal(spell is not null, data.RecallItemHasSpell, $"map {map}: it has a spell");
                if (spell is not null) TestAssert.Equal(spell, data.RecallSpellName, $"map {map}: the spell");
            }
        }
        finally
        {
            GameMaps.AramMatch = false;
        }
    }

    // ExpirationTimer hides its unit: the shadows wore it, so the client drew their particles and no body.
    [Check("authored312.zed-shadows-are-drawn-while-they-live-and-hidden-once-dead")]
    public static void ZedShadowsAreDrawn()
    {
        foreach (var slot in new[] { 1, 3 })
        {
            using var match = Arena("Zed", 7300);
            TestAssert.True(slot == 1 ? match.Cast(1, at: new Position2(7000, 7300)) : match.Cast(3, match.Foe), $"slot {slot} casts");
            var seen = new HashSet<uint>();
            Entity[] shadows() => match.Runtime.World.Entities.Values.Where(unit => unit.StatCharacterName == "ZedShadow" && !unit.Buffs.Any(buff => buff.Name == "ExpirationTimer")).ToArray();
            for (var step = 0; step < 180; step++)
            {
                match.Advance(1.0 / 30.0);
                foreach (var shadow in shadows())
                {
                    if (shadow.Alive) seen.Add(shadow.NetId);
                    var hidden = (Amberline.Simulation.Buffs.CharacterState.ActionWord(shadow) & Amberline.Simulation.Buffs.CharacterState.NoRenderBit) != 0;
                    TestAssert.Equal(!shadow.Alive, hidden, $"slot {slot}: hidden only once dead");
                }
            }
            TestAssert.Equal(slot == 1 ? 1 : 3, seen.Count, $"slot {slot}: the shadows it makes");
            TestAssert.False(shadows().Any(shadow => shadow.Alive), $"slot {slot}: all gone");
        }
    }

    // S2C_UnitSetLookAt (0x10F) right before the cast answer: type 0 a direction, 1 a point, 2 a unit (3.12 replays).
    [Check("authored312.a-cast-tells-where-its-caster-aims")]
    public static void CastsAim()
    {
        var failures = new List<string>();
        foreach (var (champion, slot, expected) in new[]
                 {
                     ("Lucian", 0, 2), ("Lucian", 1, 1), ("Lucian", 2, -1), ("Lucian", 3, 0), ("Zed", 0, 1), ("Zed", 1, -1), ("Zed", 2, -1), ("Thresh", 2, 0),
                     ("Vi", 0, 0), ("Vi", 3, 2), ("Nami", 0, 1), ("Nami", 1, 2), ("Jinx", 2, -1), ("Zac", 0, 1), ("Zac", 3, -1), ("Lissandra", 1, -1),
                 })
        {
            using var match = Arena(champion);
            var wire = Observe(match, Team.Order, match.Hero);
            var from = wire.Packets.Count;
            if (!match.Cast(slot, match.Foe) && !match.Cast(slot, at: match.Foe.Position)) { failures.Add($"{champion} {slot} not cast"); continue; }
            match.Advance(1.0 / 30.0);
            var sent = wire.Packets.Skip(from).Select(item => item.Packet.Plaintext.ToArray()).ToList();
            // The hero also attacks the foe beside him: his attacks have an aim of their own.
            var answer = sent.FindIndex(p => p[0] == 0xBE);
            var aim = answer <= 0 ? -1 : sent.FindIndex(answer - 1, 1, p => p.Length == 24 && p[0] == SpellPackets.Extended312Opcode && BitConverter.ToUInt16(p, 5) == SpellPackets.UnitSetLookAt312 && BitConverter.ToUInt32(p, 1) == match.Hero.NetId);
            var type = aim < 0 ? -1 : sent[aim][7];
            if (type != expected) failures.Add($"{champion} {slot}: type {type}, Riot {expected}");
            if (aim < 0) continue;
            var x = BitConverter.ToSingle(sent[aim], 8);
            if (type == 0 ? x <= 0 : x < 7395) failures.Add($"{champion} {slot}: x {x}");
            if (BitConverter.ToUInt32(sent[aim], 20) != (type == 2 ? match.Foe.NetId : 0)) failures.Add($"{champion} {slot}: target");
        }
        TestAssert.True(failures.Count == 0, string.Join(" / ", failures));
    }

    [Check("authored312.nami-aqua-prison-stuns-and-ebb-and-flow-bounces-three-times")]
    public static void NamiQW()
    {
        using var match = Arena("Nami");
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(1.5);
        TestAssert.Near(Effect("NamiQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1");
        HasBuff(match.Foe, "NamiQDebuff");
        match.Refill();
        match.Ally.Position = new Position2(7300, 7200);
        match.Ally.Health = 200;
        match.Hero.Health = 200;
        var before = (match.Ally.Health, match.Hero.Health);
        TestAssert.True(match.Cast(1, match.Ally), "W casts on the ally");
        match.Advance(1.5);
        TestAssert.Equal(2, SpellHits(match).Count, "it bounces to the enemy");
        TestAssert.True(match.Ally.Health > before.Item1 + 20 && match.Hero.Health > before.Item2 + 20, $"it heals the ally, then her ({before} -> {match.Ally.Health}, {match.Hero.Health})");
    }

    [Check("authored312.vi-vault-breaker-grows-with-the-charge")]
    public static void ViQ()
    {
        using var match = Arena("Vi", 7300);
        double Charged(double seconds)
        {
            match.Hero.Position = new Position2(7000, 7000);
            Bare(match.Foe, 7300);
            match.Refill();
            TestAssert.True(match.Cast(0, at: new Position2(7800, 7000)), "Q starts to charge");
            match.Advance(seconds);
            match.Runtime.Spells.UpdateCharge(match.Hero, new Amberline.Network.Protocol.ChargePackets.ChargeUpdate(0, false, true, 7800f, 0f, 7000f));
            match.Advance(1.5);
            return SpellHits(match).Last();
        }
        double quick = Charged(0.1), full = Charged(1.4);
        TestAssert.True(quick >= Effect("ViQ", 1) - 0.05 && quick < full, $"a short charge deals less ({quick}, {full})");
        TestAssert.Near(Effect("ViQ", 2), full, 0.05, "a full one Effect2");
    }

    [Check("authored312.vi-assault-and-battery-reaches-the-champion")]
    public static void ViR()
    {
        using var match = Arena("Vi", 7600);
        TestAssert.True(match.Cast(3, match.Foe), "R casts on a champion");
        match.Advance(2.0);
        TestAssert.Near(Effect("ViR", 1), SpellHits(match).Last(), 0.05, "R deals Effect1");
    }

    [Check("authored312.vi-assault-and-battery-strikes-within-165")]
    public static void ViRStrikes()
    {
        // 3.11 to 3.13 replays: 134 to 165 between her and her target at the strike (36 runs measured).
        foreach (var foeAt in new[] { 7500.0, 7600.0, 7750.0 })
        {
            using var match = Arena("Vi", foeAt);
            TestAssert.True(match.Cast(3, match.Foe), "R casts on a champion");
            for (var step = 0; step < 60 && Buff(match.Foe, "ViRDunkStun") is null; step++) match.Advance(0.0324);
            var gap = Math.Abs(match.Foe.Position.X - match.Hero.Position.X);
            TestAssert.True(Buff(match.Foe, "ViRDunkStun") is not null && gap is > 115 and <= 165.01, $"the strike, {gap:0} from the target");
        }
    }

    [Check("authored312.a-line-meets-a-unit-the-step-before-its-head-passes-the-centre")]
    public static void LineContact()
    {
        // 3.11 and 3.12 replays: Mystic Shot (0.25 s, 2000 a second) reaches a resting unit no later than its head would, and a step sooner at most.
        // It leaves at the eighth step of 0.0324 s; the clock is read at the end of the step that holds the hit, one step on.
        var late = new List<double>();
        foreach (var gap in new[] { 500.0, 521.0, 542.0, 563.0, 584.0 })
        {
            using var match = Arena("Ezreal", 7000 + gap);
            var start = match.Runtime.Spells.CurrentTime;
            TestAssert.True(match.Cast(0, at: new Position2(8000, 7000)), "Q casts");
            for (var step = 0; step < 40 && HitsOn(match, "Foe").Count == 0; step++) match.Advance(0.0324);
            late.Add(match.Runtime.Spells.CurrentTime - start - 0.0324 - (8 * 0.0324) - gap / 2000.0);
        }
        TestAssert.True(late.All(value => value is > -0.034 and < 0.006), "after the head: " + string.Join(", ", late.Select(value => $"{value:0.000}")));
    }

    [Check("authored312.thresh-death-sentence-holds-the-enemy-and-flay-hits")]
    public static void ThreshQE()
    {
        using var match = Arena("Thresh");
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(1.0);
        TestAssert.Near(Effect("ThreshQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1");
        HasBuff(match.Foe, "ThreshQ");
        match.Advance(3.0);
        match.Foe.Position = new Position2(7250, 7000);
        TestAssert.True(match.Cast(2, match.Foe), "E casts");
        match.Advance(0.8);
        TestAssert.Near(Effect("ThreshE", 1), SpellHits(match).Last(), 0.05, "E deals Effect1");
    }

    [Check("authored312.thresh-cannot-flash-during-the-wind-up-of-death-sentence")]
    public static void ThreshNoFlash()
    {
        using var match = Arena("Thresh", 9000);
        match.Hero.SummonerSpells = ["SummonerFlash", "SummonerDot"];
        TestAssert.True(match.Cast(0, at: new Position2(7800, 7000)), "Q casts");
        match.Advance(0.2);
        TestAssert.True(match.Hero.SpellSeals.IsSealed(true, 0), "Flash is sealed (V3.08)");
        match.Advance(0.5);
        TestAssert.True(!match.Hero.SpellSeals.IsSealed(true, 0), "and free again once the scythe has left");
    }

    [Check("authored312.quinn-blinding-assault-blinds-and-vault-marks")]
    public static void QuinnQE()
    {
        using var match = Arena("Quinn");
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(0.9);
        TestAssert.Near(Effect("QuinnQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1");
        HasBuff(match.Foe, "QuinnQ");
        match.Advance(5.0);
        TestAssert.True(match.Cast(2, match.Foe), "E casts");
        match.Advance(0.5);
        TestAssert.Near(Effect("QuinnE", 2), SpellHits(match).Last(), 0.05, "E deals Effect2");
        HasBuff(match.Foe, "QuinnW");
    }

    [Check("authored312.zac-spells-cost-his-health-and-leave-goo")]
    public static void ZacQ()
    {
        using var match = Arena("Zac", 7300);
        var before = match.Hero.Health;
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(0.5);
        TestAssert.Near(before * 0.96, match.Hero.Health, 1, "Q takes 4 percent of his health");
        match.Advance(0.5);
        TestAssert.Near(Effect("ZacQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1");
    }

    [Check("authored312.zac-grows-and-shrinks-with-his-health")]
    public static void ZacSize()
    {
        using var match = Arena("Zac", 9000);
        double Scale(double health, double most)
        {
            for (var step = 0; step < 15; step++)
            {
                match.Hero.MaxHealth = most;
                match.Hero.Health = health * most;
                match.Advance(1.0 / 30.0);
            }
            return 1 + match.Hero.Buffs.Sum(buff => buff.Payload.ScaleSkinCoef);
        }
        var bare = 455 + 95.0 * match.Hero.Level;
        TestAssert.Near(1.0, Scale(1.0, bare), 0.005, "full health, no bonus health");
        TestAssert.Near(0.85, Scale(0.5, bare), 0.005, "half his health");
        TestAssert.Near(1.15, Scale(1.0, bare + 1000), 0.005, "1000 bonus health");
        TestAssert.Near(0.925, Scale(0.5, bare + 1000), 0.005, "half of it");
        TestAssert.Near(1.35, Scale(1.0, bare + 5000), 0.005, "the most");
    }

    [Check("authored312.lissandra-ice-shard-slows-and-ring-of-frost-roots")]
    public static void LissandraQW()
    {
        using var match = Arena("Lissandra");
        TestAssert.True(match.Cast(0, at: new Position2(7600, 7000)), "Q casts");
        match.Advance(0.8);
        TestAssert.Near(Effect("LissandraQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1");
        HasBuff(match.Foe, "LissandraQMissile");
        TestAssert.True(match.Cast(1), "W casts");
        match.Advance(0.2);
        TestAssert.Near(Effect("LissandraW", 1), SpellHits(match).Last(), 0.05, "W deals Effect1");
        HasBuff(match.Foe, "LissandraWFrozen");
    }

    [Check("authored312.aatrox-dark-flight-knocks-up")]
    public static void AatroxQ()
    {
        using var match = Arena("Aatrox", 7600);
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(0.8);
        TestAssert.Near(Effect("AatroxQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1");
        HasBuff(match.Foe, "AatroxQKnockup");
        match.Advance(1.1);
        HasBuff(match.Foe, "AatroxQKnockup", false);
    }

    // Riot (3.11 replays): at a turret, the inhibitor and the nexus the attacks do not count, and a third attack that is ready stays ready, heals nothing
    // and adds nothing. Life steal gives nothing there either (3.11 to 3.13).
    [Check("authored312.aatrox-third-attack-and-life-steal-pass-structures-by")]
    public static void AatroxOnStructures()
    {
        foreach (var (type, kind) in new[] { (UnitType.Turret, EntityKind.Turret), (UnitType.Structure, EntityKind.Inhibitor), (UnitType.Structure, EntityKind.Nexus) })
        foreach (var (mode, ready) in new[] { ("AatroxWLife", "AatroxWONHLifeBuff"), ("AatroxWPower", "AatroxWONHPowerBuff") })
        {
            using var match = Arena("Aatrox", 7150);
            if (mode == "AatroxWPower") { TestAssert.True(match.Cast(1), "W casts"); match.Advance(0.6); }
            HasBuff(match.Hero, mode);
            var building = match.Runtime.World.Register(new Entity(match.Runtime.World.Allocate(type), kind, type, match.Foe.Team, new Position2(7000, 7150))
                { Name = "Building", MaxHealth = 9000, Health = 9000 });
            match.Hero.Health = match.Hero.MaxHealth * 0.4;
            void Hit(Entity target) => TestAssert.True(match.Runtime.Combat.ApplyHit(match.Hero.NetId, target.NetId, 100, DamageType.Physical, DamageSourceKind.Basic));
            for (var hit = 0; hit < 4; hit++) Hit(building);
            HasBuff(match.Hero, ready, false);
            for (var hit = 0; hit < 2; hit++) Hit(match.Foe);
            HasBuff(match.Hero, ready);
            var (life, stone) = (match.Hero.Health, building.Health);
            match.Hero.LifeSteal = 0.5;
            Hit(building);
            HasBuff(match.Hero, ready);
            TestAssert.Near(stone - 100, building.Health, 0.01, $"{kind}: the attack and nothing more");
            TestAssert.Near(life, match.Hero.Health, 0.01, $"{kind}, {mode}: neither healed nor paid");
            match.Hero.LifeSteal = 0.0;
            Hit(match.Foe);
            HasBuff(match.Hero, ready, false);
            TestAssert.True(match.Hero.Health > life == (mode == "AatroxWLife"), $"{mode}: the third attack on a champion {life} -> {match.Hero.Health}");
        }
    }

    // The throws of 8 to 10 units are read to a few units of the lattice (Riot: 1.4 to 1.95 s for Vi), and MovementSystem.OffClientAxis
    // turns the slow ones off the axes.
    // Riot sends a throw at length / time, whatever the length: a wall that moves the landing changes neither the time nor the height (3.11 and 3.12 replays, 0x63).
    [Check("authored312.a-throw-lasts-the-same-beside-a-wall")]
    public static void Throws()
    {
        var failures = new List<string>();
        foreach (var (champion, slot, length, seconds) in new[]
                 {
                     ("Aatrox", 0, 10.0, 1.0), ("Nami", 3, 80.0, 0.5), ("Thresh", 2, 200.0, 0.38), ("Quinn", 2, 75.0, 0.3), ("Zac", 3, 250.0, 0.5), ("Vi", 3, 8.0, 1.57), ("Nami", 0, 10.0, 2.7),
                 })
        foreach (var wall in new[] { false, true })
        {
            using var match = Arena(champion, 7200);
            if (wall)
            {
                match.Foe.Position = new Position2(4061, 10142);
                match.Hero.Position = new Position2(4261, 10142);
            }
            else match.Foe.Position = new Position2(7170, 7110);  // off the axes, which the client cannot draw a dash along
            var label = $"{champion} {slot}{(wall ? " beside a wall" : "")}";
            if (!match.Cast(slot, match.Foe) && !match.Cast(slot, at: match.Foe.Position)) { failures.Add($"{label} not cast"); continue; }
            ForcedMoveState? thrown = null;
            for (var step = 0; step < 90 && thrown is null; step++)
            {
                match.Advance(1.0 / 30.0);
                thrown = match.Foe.ForcedMove;
            }
            if (thrown is null) { failures.Add($"{label}: not thrown"); continue; }
            var way = Math.Sqrt(Math.Pow(thrown.Destination.X - match.Foe.Position.X, 2) + Math.Pow(thrown.Destination.Z - match.Foe.Position.Z, 2));
            if (Math.Abs(way / thrown.Speed - seconds) > seconds * (length < 20 ? 0.26 : 0.12)) failures.Add($"{label}: {way / thrown.Speed:F2} s, Riot {seconds}");
            if (!wall && Math.Abs(way - length) > length * 0.12 + 11) failures.Add($"{label}: {way:F0} long, Riot {length}");
        }
        TestAssert.True(failures.Count == 0, string.Join(" / ", failures));
    }

    [Check("authored312.passive-tooltips-carry-the-values-of-the-replays")]
    public static void PassiveTooltips()
    {
        using (var lucian = Arena("Lucian"))
        {
            lucian.Advance(1.2);
            var buff = lucian.Hero.Buffs.Single(item => item.Name == "LucianPassive").Payload;
            TestAssert.Near(Math.Floor(lucian.Hero.AttackDamage * 0.5), buff.TooltipValue1, 1e-3, "@f1@ is half of the attack damage");
        }
        using (var nami = Arena("Nami"))
            TestAssert.Near(40, nami.Hero.Buffs.Single(item => item.Name == "NamiPassive").Payload.TooltipValue1, 1e-3, "@f1@ is the speed");
        using var zac = Arena("Zac");
        zac.Advance(1.2);
        TestAssert.Near(Math.Floor(zac.Hero.MaxHealth * 0.04), zac.Hero.Buffs.Single(item => item.Name == "ZacPassiveChunkDrop").Payload.TooltipValue1,
            1e-3, "@f1@ is what a chunk gives back");
        var w = zac.Hero.ScriptSpellTooltips[1];
        TestAssert.Equal(5, w.Length, "W has a fourth value");
        TestAssert.Near(zac.Hero.Health * 0.04, w[3], 0.05, "@f4@ is the price of W");
        TestAssert.Near(zac.Hero.Health * 0.04, zac.Hero.ScriptSpellTooltips[2][0], 0.05, "@f1@ is the price of E");
    }

    [Check("authored312.effects-aim-at-the-point-of-the-replays")]
    public static void EffectPoints()
    {
        // The target point is the script's for Lucian's line, Thresh's Flay and Nami's wave, the effect's own for Zac's W (Fx312).
        foreach (var (champion, slot, effect) in new[]
                 { ("Lucian", 0, "Lucian_Q_laser.troy"), ("Lucian", 0, "lucian_q_laser_red.troy"), ("Thresh", 2, "Thresh_E_Warn_green.troy"), ("Nami", 3, "Nami_R_tar.troy"), ("Zac", 1, "Zac_W_cas.troy") })
        {
            using var match = Arena(champion);
            TestAssert.True(slot == 0 ? match.Cast(slot, match.Foe) : match.Cast(slot, at: match.Foe.Position), $"{champion} casts");
            match.Advance(2.0);
            var call = match.Log.EffectCalls.First(item => string.Equals(item.Name, effect, StringComparison.OrdinalIgnoreCase));
            TestAssert.False(Amberline.Simulation.Spells.Bb.Fx150TargetPoint.IsOrigin(effect), $"{effect} does not aim at the origin");
            if (champion == "Zac")
            {
                TestAssert.True(call.TargetPoint is null, "no point of its own: the effect's");
                continue;
            }
            var point = call.TargetPoint!.Value;
            if (champion == "Lucian") TestAssert.Near(1140, point.X - match.Hero.Position.X, 2, $"{effect} ends 1140 from him");
            if (champion == "Nami") TestAssert.Near(match.Hero.Position.X, point.X, 2, $"{effect} aims at her");
        }
    }

    [Check("authored312.effects-of-the-replays-that-were-missing")]
    public static void MissingEffects()
    {
        static List<string> Names(Match match) => match.Log.EffectCalls.Select(call => call.Name).ToList();
        static int Count(Match match, string name) => Names(match).Count(item => string.Equals(item, name, StringComparison.OrdinalIgnoreCase));
        using (var jinx = Arena("Jinx", 9500))
        {
            TestAssert.True(jinx.Cast(3, at: jinx.Foe.Position), "the rocket leaves");
            jinx.Advance(1.2);
            TestAssert.Equal(0, Count(jinx, "Jinx_R_Booster.troy"), "not yet");
            jinx.Advance(0.3);
            var booster = jinx.Log.EffectCalls.Single(call => call.Name == "Jinx_R_Booster.troy");
            TestAssert.Near(1275, booster.Source!.Value.X - jinx.Hero.Position.X, 60, "0.75 s after it left");
        }
        using (var lucian = Arena("Lucian"))
        {
            TestAssert.True(lucian.Cast(2, at: new Position2(7000, 7400)), "E casts");
            lucian.Advance(4.3);
            TestAssert.Equal(0, Count(lucian, "Lucian_P_sound_only.troy"), "not yet");
            lucian.Advance(0.5);
            TestAssert.Equal(1, Count(lucian, "Lucian_P_sound_only.troy"), "2 s before the double shot is lost");
        }
        using (var vi = Arena("Vi", 7100))
        {
            for (var swing = 0; swing < 3; swing++) Attack(vi, vi.Foe, 1.7);
            HasBuff(vi.Foe, "ViWShred");
            TestAssert.Equal(0, Count(vi, "VI_ArmorShred_Dragon.troy"), "for the dragon and the baron alone");
        }
        foreach (var skin in new[] { 0, 1 })
        {
            using var zed = Arena("Zed", 7150);
            zed.Hero.SkinId = skin;
            TestAssert.True(zed.Cast(2, at: zed.Foe.Position), "E casts");
            zed.Advance(0.5);
            TestAssert.Equal(1 - skin, Count(zed, "Zed_E_Tar.troy"), $"skin {skin}");
            TestAssert.Equal(skin, Count(zed, "Zed_StormBlade_E_Tar.troy"), $"skin {skin}");
        }
        foreach (var skin in new[] { 0, 2 })
        {
            using var thresh = Arena("Thresh", 7900);
            thresh.Hero.SkinId = skin;
            TestAssert.True(thresh.Cast(3, thresh.Hero), "R casts");
            thresh.Advance(0.8);
            TestAssert.Equal(skin == 2 ? 5 : 0, Count(thresh, "Thresh_Skin02_R_Sparks.troy"), $"skin {skin}");
            var walls = thresh.Log.EffectCalls.Where(call => call.Name == "Thresh_R_wall.troy").ToList();
            TestAssert.Equal(5, walls.Count, "five walls");
            foreach (var wall in walls)
                TestAssert.Near(470, Math.Sqrt(Math.Pow(wall.TargetPoint!.Value.X - wall.Source!.Value.X, 2) + Math.Pow(wall.TargetPoint.Value.Z - wall.Source.Value.Z, 2)), 3, "corner to corner");
            TestAssert.False(Amberline.Simulation.Spells.Bb.Fx150TargetPoint.IsOrigin("Thresh_R_wall.troy"), "not to the map's origin");
        }
    }

    // Sight as the 3.12 replays have it (AddUnitPerceptionBubble, AddPosPerceptionBubble). Gone: taken off before 5 s.
    [Check("authored312.sight-of-the-replays")]
    public static void SightOfTheReplays()
    {
        (string Champion, int Slot, bool OnHero, double At, double Radius, double Seconds, int Count, bool Mine, bool Gone)[] rows =
        [
            ("Zed", 3, false, 7400, 100, 3.5, 2, true, false), ("Vi", 3, false, 7400, 50, 0.5, 1, true, false), // The 5 s one that Riot sends with it falls on the same live sight, whose time each one resets.
            ("Vi", 3, false, 7400, 50, 6, 1, true, true), ("Vi", 3, false, 7400, 50, 1, 1, true, false), ("Quinn", 1, true, 7400, 1900, 2, 1, true, false),
            ("Nami", 0, false, 7300, 250, 1.5, 1, true, false), ("Jinx", 1, false, 7400, 100, 20, 2, true, true), ("Lucian", 1, false, 7400, 200, 1, 1, true, false),
            ("Lucian", 3, false, 7400, 125, 0.25, 0, false, false), ("Thresh", 1, false, 7400, 250, 1, 1, true, false), ("Thresh", 0, false, 7400, 400, 20, 1, true, true),
            ("Thresh", 0, false, 7400, 50, 20, 1, true, true),
        ];
        var failures = new List<string>();
        foreach (var row in rows)
        {
            using var match = Arena(row.Champion, row.At);
            var label = $"{row.Champion} slot {row.Slot} radius {row.Radius} for {row.Seconds}";
            if (!(row.OnHero ? match.Cast(row.Slot, match.Hero) : row.Slot == 3 && row.Champion is "Zed" or "Vi" ? match.Cast(row.Slot, match.Foe) : match.Cast(row.Slot, at: match.Foe.Position))) { failures.Add($"{label}: not cast"); continue; }
            var seen = new Dictionary<uint, TimedVisionBubble>();
            for (var step = 0; step < 150; step++)
            {
                match.Advance(1.0 / 30.0);
                foreach (var bubble in match.Runtime.World.TimedVisionBubbles)
                    if (Math.Abs(bubble.Radius - row.Radius) < 0.5 && Math.Abs(bubble.Remaining - row.Seconds) < 0.1) seen.TryAdd(bubble.BubbleId, bubble);
            }
            // The Culling gives it at each hit: two hits less than 0.25 s apart keep the same one alive.
            var hits = match.Log.EffectCalls.Count(call => call.Name == "Lucian_R_tar.troy");
            if (row.Count > 0 ? seen.Count != row.Count : seen.Count == 0 || seen.Count > hits) failures.Add($"{label}: {seen.Count} of {row.Count}");
            foreach (var bubble in seen.Values)
                if (bubble.Team == match.Hero.Team != row.Mine) failures.Add($"{label}: for {bubble.Team}");
            if (row.Gone && match.Runtime.World.TimedVisionBubbles.Any(bubble => seen.ContainsKey(bubble.BubbleId))) failures.Add($"{label}: still there");
            if (match.Module.ScriptFailures.Count != 0) failures.Add($"{label}: {string.Join(" | ", match.Module.ScriptFailures.Select(failure => failure.Message))}");
        }
        TestAssert.True(failures.Count == 0, string.Join("\n", failures));
    }

    // The lengths and types Riot's server announces (AddBuff, 3.12 replays; 3.11 for Aatrox and Lissandra), and when the buff really goes.
    [Check("authored312.buffs-last-as-long-as-in-the-replays")]
    public static void BuffLengths()
    {
        static double Life(Match match, Entity unit, string name)
        {
            var begun = match.Runtime.World.Clock.Now();
            for (var step = 0; step < 200 && Buff(unit, name) is not null; step++) match.Advance(1.0 / 30.0);
            return match.Runtime.World.Clock.Now() - begun;
        }
        using (var lissandra = Arena("Lissandra", 7200))
        {
            TestAssert.True(lissandra.Cast(1), "W casts");
            lissandra.Advance(0.05);
            TestAssert.Near(1.2, Buff(lissandra.Foe, "LissandraWFrozen")!.TimerSpan, 1e-3, "rank 1 roots for 1.2 s");
        }
        using (var zac = Arena("Zac"))
        {
            TestAssert.True(zac.Cast(3), "R casts");
            zac.Advance(0.05);
            TestAssert.Near(4, Buff(zac.Hero, "ZacR")!.TimerSpan, 1e-3, "Let's Bounce!");
            TestAssert.Near(4.05, Life(zac, zac.Hero, "ZacR"), 0.2, "and it goes then");
            TestAssert.Equal(4, zac.Log.EffectCalls.Count(call => call.Name is "Zac_R_FirstSlam.troy" or "Zac_R_SmallerSlam.troy"), "after four slams");
        }
        foreach (var last in new[] { 2.8, 2.9, 2.95, 2.97, 2.98, 2.99, 2.999 })
        {
            // An attack speed that brings the thirteenth and last shot this long after the first instant.
            using var lucian = Arena("Lucian");
            double Rate() => 2.5 + 2.5 / Amberline.Simulation.Stats.HeroAttackTimings.For(lucian.Hero, lucian.Runtime.Spells.Data).Period;
            var speed = lucian.Hero.AttackSpeedMod * (13 / last - 2.5) / (Rate() - 2.5);
            TestAssert.True(lucian.Cast(3, at: new Position2(8000, 7000)), "R casts");
            for (var step = 0; step < 30 && Buff(lucian.Hero, "LucianR") is null; step++)
            {
                lucian.Hero.AttackSpeedMod = speed;
                lucian.Advance(1.0 / 30.0);
            }
            TestAssert.Near(3, Buff(lucian.Hero, "LucianR")!.TimerSpan, 1e-3, "The Culling");
            var life = Life(lucian, lucian.Hero, "LucianR");
            TestAssert.Equal(13, lucian.Log.Casts.Count - 1, $"no shot is lost when the last one is due at {last} ({life:0.000} s)");
        }
        using (var aatrox = Arena("Aatrox"))
        {
            aatrox.Advance(1.0);
            HasBuff(aatrox.Hero, "AatroxPassiveReady");
            ((Amberline.Simulation.Spells.ISpellCombatService)typeof(Amberline.Simulation.Spells.SpellSystem)
                .GetField("_combat", System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(aatrox.Runtime.Spells)!).ApplyDamage(aatrox.Foe, aatrox.Hero, 100000, DamageType.True, DamageSourceKind.Spell);
            var stasis = Buff(aatrox.Hero, "AatroxPassiveDeath")!;
            TestAssert.Near(3.25, stasis.TimerSpan, 1e-3, "announced");
            TestAssert.Near(3.0, Life(aatrox, aatrox.Hero, "AatroxPassiveDeath"), 0.13, "ended by the script");
        }
    }

    [Check("authored312.thresh-lantern-and-souls-show-the-other-team-its-own-effects")]
    public static void ThreshOtherTeam()
    {
        var seen = new List<(string Name, Team? Team)>();
        Amberline.Simulation.Spells.Bb.BbNativeHandlers.EffectCreateTap = create => seen.Add((create.EffectName, create.AlliedTeam));
        try
        {
            using var thresh = Arena("Thresh");
            TestAssert.True(thresh.Cast(1, at: new Position2(7300, 7000)), "W casts");
            thresh.Advance(0.6);
            TestAssert.Equal(thresh.Foe.Team, seen.Single(item => item.Name == "Thresh_Lantern_cas_red.troy").Team!.Value, "for his enemies alone");
        }
        finally { Amberline.Simulation.Spells.Bb.BbNativeHandlers.EffectCreateTap = null; }
        TestAssert.True(Amberline.Simulation.Spells.Bb.Fx312.HasPowerFlex("Thresh_Lantern_cas_red.troy"), "flag 0x100");
        TestAssert.False(Amberline.Simulation.Spells.Bb.Fx312.HasPowerFlex("Thresh_Lantern.troy"), "not on the others");
    }

    [Check("authored312.thresh-lantern-is-no-target-and-still-takes-an-ally")]
    public static void ThreshLanternIsNoTarget()
    {
        using (var thresh = Arena("Thresh", 12000))
        {
            var turret = thresh.ChaosLaneTurret;
            thresh.Hero.Position = turret.Position + new Position2(1100, 0);
            thresh.Ally.Position = turret.Position + new Position2(3000, 0);
            var minion = LaneMinion(thresh, turret.Position + new Position2(450, 100));
            TestAssert.True(thresh.Cast(1, at: turret.Position + new Position2(400, 0)), "W casts");
            TestAssert.True(Until(thresh, () => Standing(thresh, "ThreshLantern").Count == 1, 2) < 2, "the lantern lands");
            var lantern = Standing(thresh, "ThreshLantern").Single();
            TestAssert.True(Amberline.Simulation.Combat.CombatService.InRange(turret, lantern), "in the turret's reach");
            for (var step = 0; step < 90; step++)
            {
                thresh.Advance(Step);
                TestAssert.False(turret.AttackTarget == lantern.NetId, "the turret leaves it alone");
                TestAssert.False(minion.AttackTarget == lantern.NetId, "so does a minion");
            }
            TestAssert.True(lantern.Alive, "it still stands");
            TestAssert.False(thresh.Runtime.Combat.CanAttack(turret, lantern), "no attack may start on it");
            TestAssert.False(thresh.Runtime.Combat.IsTargetable(lantern, thresh.Foe), "nor may an enemy champion take it");
        }
        using (var thresh = Arena("Thresh", 12000))
        {
            thresh.Ally.Position = new Position2(7900, 7000);
            TestAssert.True(thresh.Cast(1, at: new Position2(7800, 7000)), "W casts");
            thresh.Advance(1.0);
            var lantern = Standing(thresh, "ThreshLantern").Single();
            TestAssert.True(thresh.Runtime.Spells.BeginUseChannel(thresh.Ally, lantern, "LanternWAlly"), "an ally takes it");
            thresh.Advance(1.0);
            TestAssert.Equal(0, Standing(thresh, "ThreshLantern").Count, "the lantern is used");
            TestAssert.True(Math.Abs(thresh.Ally.Position.X - thresh.Hero.Position.X) < 200, "and the ally is with Thresh");
            // Riot's servers left the light in Thresh's hand until the lantern's 6 s were over; the ally's own went out on arrival.
            var lights = thresh.Log.EffectCalls.Where(call => call.Name == "Thresh_Lantern.troy").Select(call => call.Id).ToArray();
            TestAssert.Equal(3, lights.Length, "the light of the lantern, of the ally and of Thresh");
            TestAssert.Equal(2, lights.Count(thresh.Log.Killed.Contains), "Thresh still holds his");
            thresh.Advance(3.0);
            TestAssert.Equal(2, lights.Count(thresh.Log.Killed.Contains), "5 s after the cast");
            thresh.Advance(1.8);
            TestAssert.Equal(3, lights.Count(thresh.Log.Killed.Contains), "and it goes out with the lantern's time");
        }
    }

    [Check("authored312.darius-pulls-over-a-wall-he-stands-against")]
    public static void DariusPullsOverAWallHeStandsAgainst()
    {
        using var match = Arena("Darius", 12000);
        match.Hero.Position = new Position2(9210, 9807);
        match.Foe.Position = new Position2(9360, 9807); // Behind the wall; the point 50 short of Darius is inside it.
        TestAssert.True(match.Cast(2, at: match.Foe.Position), "E casts");
        match.Advance(1.6);
        TestAssert.True(match.Foe.Position.X < 9270, "the enemy came over the wall");
    }

    [Check("authored312.sight-that-lasts-ends-with-its-buff")]
    public static void LastingSight()
    {
        static List<TimedVisionBubble> Live(Match match, double radius) => match.Runtime.World.TimedVisionBubbles.Where(bubble => Math.Abs(bubble.Radius - radius) < 0.5).ToList();
        using (var quinn = Arena("Quinn"))
        {
            TestAssert.True(quinn.Cast(2, quinn.Foe), "E casts");
            for (var step = 0; step < 40 && !quinn.Foe.Buffs.Any(buff => buff.Name == "QuinnW"); step++) quinn.Advance(0.05);
            TestAssert.Equal(quinn.Foe.NetId, Live(quinn, 150).Single().AnchorNetId, "Harrier's mark shows the unit");
            for (var step = 0; step < 100 && quinn.Foe.Buffs.Any(buff => buff.Name == "QuinnW"); step++) quinn.Advance(0.05);
            TestAssert.True(Live(quinn, 150).Single().Remaining <= 0.5, "0.5 s more once it is over");
            quinn.Advance(0.6);
            TestAssert.Equal(0, Live(quinn, 150).Count, "then nothing");
        }
        using (var zac = Arena("Zac", 8000))
        {
            TestAssert.True(zac.Cast(2, at: zac.Foe.Position), "E starts");
            zac.Advance(1.0);
            TestAssert.Equal(0, Live(zac, 350).Count, "nothing while he charges");
            var vars = ((Amberline.Simulation.Spells.Bb.BbChampionModule)zac.Module).CharVars(zac.Hero);
            vars["ChargePosition"] = Amberline.Scripting.BuildingBlocks.Runtime.BbTable.Point(zac.Foe.Position.X, 0, zac.Foe.Position.Z);
            vars["ChargeReleased"] = 1.0;
            zac.Advance(0.2);
            var landing = Live(zac, 350).Single();
            TestAssert.Equal(zac.Hero.Team, landing.Team, "for his side");
            TestAssert.True(landing.Position.X > zac.Hero.Position.X + 100, "where he will land");
            zac.Advance(1.5);
            TestAssert.Equal(0, Live(zac, 350).Count, "until he lands");
        }
        using (var zac = Arena("Zac"))
        {
            var combat = (Amberline.Simulation.Spells.ISpellCombatService)typeof(Amberline.Simulation.Spells.SpellSystem)
                .GetField("_combat", System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(zac.Runtime.Spells)!;
            combat.ApplyDamage(zac.Foe, zac.Hero, 100000, DamageType.True, DamageSourceKind.Spell);
            zac.Advance(1.5);
            var pieces = Live(zac, 1);
            TestAssert.Equal(4, pieces.Count, "one on each bloblet");
            TestAssert.True(pieces.All(bubble => bubble.Team == zac.Foe.Team && bubble.AnchorNetId != 0), "for the other side");
        }
    }

    [Check("authored312.lucian-attack-after-a-spell-fires-twice")]
    public static void LucianPassive()
    {
        using var match = Arena("Lucian");
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(0.6);
        TestAssert.Near(Effect("LucianQ", 1), SpellHits(match).Single(), 0.05, "Q deals Effect1, no bonus attack damage");
        HasBuff(match.Hero, "LucianPassiveBuff");
        var before = HitsOn(match, "Foe").Count;
        Attack(match, match.Foe, 0.9);
        TestAssert.Equal(2, HitsOn(match, "Foe").Count - before, "two shots");
        HasBuff(match.Hero, "LucianPassiveBuff", false);
    }

    [Check("authored312.vi-a-charge-cut-by-a-stun-leaves-three-seconds-and-half-the-mana")]
    public static void ViQCut()
    {
        using var match = Arena("Vi", 9000);
        var mana = match.Hero.Mana = match.Hero.MaxMana;
        TestAssert.True(match.Cast(0, at: new Position2(7800, 7000)), "Q starts to charge");
        match.Advance(0.5);
        TestAssert.True(match.Runtime.Buffs.AddBuff(match.Hero, "Stun", Amberline.Core.Buffs.BuffType.Stun, 0.5, match.Foe.NetId) is not null, "stunned");
        match.Advance(0.2);
        TestAssert.Near(2.9, match.Hero.SpellCooldowns[0], 0.15, "3 s of cooldown (V3.03)");
        TestAssert.Near(mana - 25, match.Hero.Mana, 3, "half of the 50 mana");
    }

    // Riot: the slow goes with ViQLaunch (her speed on the update after), a quarter second or so before the charge ends; the right to attack is back when the dash starts.
    [Check("authored312.vi-the-slow-of-a-kept-charge-ends-first-and-the-dash-gives-the-attack-back")]
    public static void ViQKept()
    {
        using var match = Arena("Vi", 9000);
        bool Attacks() => (Amberline.Simulation.Buffs.CharacterState.ActionWord(match.Hero) & 1u) != 0;
        double Ends(Func<bool> over)
        {
            var at = match.Now;
            while (!over() && match.Now - at < 7) match.Advance(0.03);
            return match.Now - at;
        }
        match.Advance(0.3);
        var speed = match.Hero.Speed;
        TestAssert.True(match.Cast(0, at: new Position2(7800, 7000)), "Q starts to charge");
        match.Advance(0.3);
        TestAssert.Near(speed * 0.85, match.Hero.Speed, 0.5, "15 percent slower");
        TestAssert.True(!Attacks(), "no attack while she charges");
        var fast = 0.3 + Ends(() => match.Hero.Speed > speed - 0.5);
        TestAssert.True(fast is > 3.95 and < 4.6 && Buff(match.Hero, "ViQ") is not null && !Attacks(), $"the slow ends first ({fast})");
        var end = fast + Ends(() => Buff(match.Hero, "ViQ") is null);
        TestAssert.True(end is > 4.4 and < 4.7 && Attacks(), $"the charge ends by itself ({end})");

        match.Refill();
        TestAssert.True(match.Cast(0, at: new Position2(7800, 7000)), "Q charges again");
        match.Advance(1.4);
        match.Runtime.Spells.UpdateCharge(match.Hero, new Amberline.Network.Protocol.ChargePackets.ChargeUpdate(0, false, true, 7800f, 0f, 7000f));
        match.Advance(0.1);
        TestAssert.True(Buff(match.Hero, "ViQDash") is not null && Attacks(), "the dash gives the attack back");
    }

    // The client lets go of a charge on a stop packet or a channel's answer, and never sends its release: the server held the charge to its end.
    [Check("authored312.a-stop-keeps-the-charge-and-a-recall-ends-it")]
    public static void ChargeStopsAndRecalls()
    {
        foreach (var (champion, slot, charge) in new[] { ("Vi", 0, "ViQ"), ("Varus", 0, "VarusQ"), ("Zac", 2, "ZacE") })
        foreach (var recall in new[] { false, true })
        {
            if (champion == "Zac" && !recall) continue; // Any order ends Elastic Slingshot.
            using var match = Arena(champion, 9000);
            var wire = Observe(match, Team.Order, match.Hero);
            match.Advance(0.3);
            TestAssert.True(match.Cast(slot, at: new Position2(7800, 7000)), $"{champion} starts to charge");
            match.Advance(0.5);
            var from = wire.Packets.Count;
            if (recall)
                TestAssert.True(match.Cast(Amberline.Simulation.Spells.SpellSystem.RecallSlot), $"{champion} recalls");
            else
            {
                var order = new byte[22];
                order[0] = 0x76;
                BitConverter.TryWriteBytes(order.AsSpan(1), match.Hero.NetId);
                order[5] = 10;
                var participant = match.Runtime.Session.Participants.Single(seat => seat.Hero == match.Hero);
                TestAssert.True(match.Runtime.Dependencies.Gameplay(new Amberline.Network.Sessions.SessionGameplayContext(participant, match.Hero, 1, order, null, null, match.Hero)), "the stop is taken");
            }
            TestAssert.Equal(!recall, Buff(match.Hero, charge) is not null);
            match.Advance(1.0);
            var sent = wire.Packets.Skip(from).Select(item => item.Packet.Plaintext.ToArray()).Where(packet => packet.Length > 5 && BitConverter.ToUInt32(packet, 1) == match.Hero.NetId).ToList();
            var stop = sent.FindLastIndex(packet => packet[0] == 0x39);
            if (recall)
            {
                var answer = sent.FindIndex(packet => packet[0] == 0xBE);
                TestAssert.True(answer >= 0 && stop < answer && Buff(match.Hero, "Recall") is not null, $"{champion}: the recall runs, no stop after its answer ({stop}, {answer}, {Names(match.Hero)})");
                continue;
            }
            TestAssert.Equal(-1, stop);
            match.Runtime.Spells.UpdateCharge(match.Hero, new Amberline.Network.Protocol.ChargePackets.ChargeUpdate((byte)slot, false, true, 7800f, 0f, 7000f));
            match.Advance(0.1);
            TestAssert.True(champion == "Vi" ? Buff(match.Hero, "ViQDash") is not null : Buff(match.Hero, charge) is null, $"{champion}: the release still counts");
        }
    }

    // Riot, 3.11 and 3.12 replays: aims 67, 73 and 162 degrees off the first direction land 43 to 46 degrees off it, as far as they were aimed.
    [Check("authored312.elastic-slingshot-leaps-within-45-degrees-of-the-charge")]
    public static void SlingshotCone()
    {
        foreach (var (aimed, far, lands, reach) in new[] { (0.0, 600.0, 0.0, 600.0), (30.0, 600.0, 30.0, 600.0), (-40.0, 600.0, -40.0, 600.0), (73.0, 600.0, 45.0, 600.0), (-67.0, 600.0, -45.0, 600.0), (162.0, 500.0, 45.0, 500.0), (-170.0, 4000.0, -45.0, 1150.0) })
        {
            using var match = Arena("Zac", 9000);
            match.Advance(0.3);
            var from = match.Hero.Position;
            TestAssert.True(match.Cast(2, at: new Position2(from.X + 800, from.Z)), "E starts");
            match.Advance(1.6);
            var turn = aimed * Math.PI / 180.0;
            match.Runtime.Spells.UpdateCharge(match.Hero, new Amberline.Network.Protocol.ChargePackets.ChargeUpdate(2, false, true, (float)(from.X + far * Math.Cos(turn)), 0f, (float)(from.Z + far * Math.Sin(turn))));
            match.Advance(0.1);
            TestAssert.True(Buff(match.Hero, "ZacEMove") is not null, $"{aimed}: he leaps");
            match.Advance(2.0);
            var (x, z) = (match.Hero.Position.X - from.X, match.Hero.Position.Z - from.Z);
            TestAssert.Near(lands, Math.Atan2(z, x) * 180.0 / Math.PI, 1.5, $"aimed {aimed} degrees off");
            TestAssert.Near(reach, Math.Sqrt(x * x + z * z), 30.0, $"aimed {aimed} degrees off: how far");
        }
    }

    [Check("authored312.the-end-of-a-charge-names-the-charge-after-a-summoner-spell")]
    public static void ChargeEndAfterSummoner()
    {
        foreach (var (champion, charge) in new[] { ("Vi", "ViQ"), ("Varus", "VarusQ") })
        {
            using var match = Arena(champion, 9000);
            var wire = Observe(match, Team.Order, match.Hero);
            match.Hero.SummonerSpells[0] = "SummonerHaste";
            match.Hero.SummonerCooldowns[0] = 0;
            match.Advance(0.3);
            TestAssert.True(match.Cast(0, at: new Position2(7800, 7000)), $"{champion} starts to charge");
            match.Advance(0.5);
            var self = new Position3(match.Hero.Position.X, 0, match.Hero.Position.Z);
            TestAssert.True(match.Runtime.Spells.HandleCastRequest(match.Hero, new SpellCastRequest(0, true, self, self, 0), match.Now), "Ghost goes off inside the charge");
            match.Advance(0.3);
            var from = wire.Packets.Count;
            match.Runtime.Spells.UpdateCharge(match.Hero, new Amberline.Network.Protocol.ChargePackets.ChargeUpdate(0, false, true, 7800f, 0f, 7000f));
            match.Advance(0.2);
            var end = wire.Packets.Skip(from).Select(item => item.Packet.Plaintext.ToArray()).Single(packet => packet[0] == SpellPackets.EndChargeCastAnswerOpcode);
            var name = BitConverter.GetBytes(Amberline.Simulation.Spells.SpellSystem.ProtocolHash(charge));
            TestAssert.True(end.AsSpan().IndexOf(name) > 0, $"{champion}: the end names {charge}");
        }
    }

    [Check("authored312.lucian-piercing-light-leads-a-moving-champion")]
    public static void LucianLead()
    {
        using var match = Arena("Lucian", 7500);
        // On the line through the point 80 units ahead of the target, and 170 off the line through the target itself.
        var beyond = Enemy(match, "Beyond", new Position2(8050, 7180));
        beyond.Armor = 0;
        match.Runtime.Movement.SetMoveOrder(match.Foe.NetId, new Position2(7500, 7900));
        match.Advance(0.05);
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(0.6);
        TestAssert.Equal(1, SpellHits(match, "Beyond").Count, "the line points ahead of a champion that moves (V3.12)");
    }

    [Check("authored312.jinx-zap-is-aimed-at-the-point-of-the-cast")]
    public static void JinxWAim()
    {
        // Riot (3.12 replays, 352 casts): the bolt's own cast names the point of the cast up to 1390 units, and a point 1350 units ahead (1346 to 1351) from 1407 on.
        foreach (var (at, aimed) in new[] { (500.0, 500.0), (1390.0, 1390.0), (1450.0, 1350.0), (3000.0, 1350.0) })
        {
            using var match = Arena("Jinx", 8380);
            TestAssert.True(match.Cast(1, at: new Position2(7000 + at, 7000)), "W casts");
            match.Advance(1.4);
            var bolt = match.Log.Casts.Single(cast => cast.SpellHash == Amberline.Simulation.Spells.SpellSystem.ProtocolHash("JinxWMissile"));
            TestAssert.Near(7000 + aimed, bolt.TargetPosition.X, 3.0, $"the point the bolt is aimed at, cast at {at}");
            TestAssert.Near(7000, bolt.TargetPosition.Z, 1.0, "on the line of the cast");
            TestAssert.Equal(1, SpellHits(match).Count, $"the bolt flies its full range, cast at {at}");
        }
    }

    [Check("authored312.jinx-rockets-burst-and-cost-mana-and-the-minigun-winds-up")]
    public static void JinxQ()
    {
        using var match = Arena("Jinx");
        var near = Enemy(match, "Near", new Position2(7500, 7150));
        near.Armor = 0;
        HasBuff(match.Hero, "JinxQIcon");
        Attack(match, match.Foe);
        HasBuff(match.Hero, "JinxQRamp");
        TestAssert.Equal(0, HitsOn(match, "Near").Count, "a bullet hits one unit");
        TestAssert.True(match.Cast(0), "Q casts");
        match.Advance(0.1);
        HasBuff(match.Hero, "JinxQ");
        HasBuff(match.Hero, "JinxQIcon", false);
        match.Runtime.Spells.CancelOrder(match.Hero);
        match.Advance(1.0);
        var mana = match.Hero.Mana;
        var before = HitsOn(match, "Foe").Count;
        Attack(match, match.Foe, 0.9);
        TestAssert.Equal(1, HitsOn(match, "Foe").Count - before, "one rocket");
        TestAssert.Near(1.1 * HitsOn(match, "Foe")[0].Raw, HitsOn(match, "Foe").Last().Raw, 0.05, "110 percent");
        TestAssert.Near(HitsOn(match, "Foe").Last().Raw, HitsOn(match, "Near").Single().Raw, 0.05, "the same around the target");
        TestAssert.True(mana - match.Hero.Mana > Effect("JinxQ", 4) - 3, $"a rocket costs Effect4 mana ({mana} -> {match.Hero.Mana})");
    }

    [Check("authored312.jinx-chompers-hold-one-champion-once-and-burn-in-three-parts")]
    public static void JinxE()
    {
        using var match = Arena("Jinx", 7700);
        TestAssert.True(match.Cast(2, match.Foe), "E casts");
        match.Advance(1.1);
        HasBuff(match.Foe, "JinxEMineSnare");
        match.Advance(1.6);
        var hits = SpellHits(match);
        TestAssert.Equal(3, hits.Count, "three parts");
        TestAssert.Near(Effect("JinxE", 1), hits.Sum(), 0.1, "Effect1 in all");
    }

    [Check("authored312.jinx-rocket-speeds-up-and-hits-harder-after-a-second")]
    public static void JinxR()
    {
        using var match = Arena("Jinx", 7300);
        match.Foe.Health = match.Foe.MaxHealth = 5000;
        match.Hero.Position = new Position2(3000, 7000);
        Bare(match.Foe, 5500);
        TestAssert.True(match.Cast(3, at: new Position2(9000, 7000)), "R casts");
        // 0.6 s of cast, 0.75 s at 1700, the last 1225 units at 2200: 1.907 s. At 1700 all the way it would be 2.07 s.
        match.Advance(2.0);
        var missing = HitsOn(match, "Foe").Where(hit => !hit.Kind.StartsWith("Spell")).Sum(hit => hit.Dealt); // a turret's shot
        TestAssert.Near(Effect("JinxRWrapper", 2) + Effect("JinxRWrapper", 3) / 100 * missing, SpellHits(match).Single(), 2, "Effect2 after a second of flight, and Effect3 percent of the missing health");
    }

    private static void Slay(Match match, Entity unit) =>
        ((Amberline.Simulation.Spells.ISpellCombatService)typeof(Amberline.Simulation.Spells.SpellSystem)
            .GetField("_combat", System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(match.Runtime.Spells)!)
            .ApplyDamage(unit == match.Hero ? match.Foe : match.Hero, unit, 100000, DamageType.True, DamageSourceKind.Spell);

    private static List<Entity> Standing(Match match, string character) =>
        match.Runtime.World.Entities.Values.Where(unit => unit.Alive && unit.StatCharacterName == character).ToList();

    private static double Until(Match match, Func<bool> done, double most)
    {
        var begun = match.Runtime.World.Clock.Now();
        while (!done() && match.Runtime.World.Clock.Now() - begun < most) match.Advance(1.0 / 30.0);
        return match.Runtime.World.Clock.Now() - begun;
    }

    [Check("authored312.thresh-death-sentence-winds-up-for-half-a-second")]
    public static void ThreshWindUp()
    {
        using var match = Arena("Thresh", 7300);
        TestAssert.True(match.Cast(0, match.Foe), "Q casts");
        match.Advance(0.4);
        TestAssert.Equal(1, match.Log.Casts.Count(cast => cast.SpellHash == Amberline.Simulation.Spells.SpellSystem.ProtocolHash("ThreshQInternal")), "the wind-up is a cast of its own (Riot)");
        HasBuff(match.Foe, "ThreshQ", false);
        TestAssert.Near(0.65, 0.4 + Until(match, () => Buff(match.Foe, "ThreshQ") is not null, 2), 0.12, "0.5 s, then the way to the enemy");
    }

    [Check("authored312.what-a-spell-leaves-on-the-ground-goes-in-time-and-with-its-caster")]
    public static void PlacedUnits()
    {
        using (var thresh = Arena("Thresh"))
        {
            TestAssert.True(thresh.Cast(1, at: new Position2(7300, 7000)), "W casts");
            TestAssert.Near(0.46, Until(thresh, () => Standing(thresh, "ThreshLantern").Count == 1, 2), 0.08, "the lantern lands");
            TestAssert.Near(6.0, Until(thresh, () => Standing(thresh, "ThreshLantern").Count == 0, 9), 0.1, "and stands 6 s");
        }
        using (var thresh = Arena("Thresh"))
        {
            TestAssert.True(thresh.Cast(1, at: new Position2(7300, 7000)), "W casts");
            thresh.Advance(1.0);
            Slay(thresh, thresh.Hero);
            thresh.Advance(0.1);
            TestAssert.Equal(0, Standing(thresh, "ThreshLantern").Count, "the lantern goes with him");
        }
        using (var zed = Arena("Zed"))
        {
            TestAssert.True(zed.Cast(1, at: new Position2(7000, 7300)), "W casts");
            zed.Advance(1.0);
            TestAssert.Equal(1, Standing(zed, "ZedShadow").Count, "a shadow");
            Slay(zed, zed.Hero);
            zed.Advance(0.1);
            TestAssert.Equal(0, Standing(zed, "ZedShadow").Count, "it goes with him");
        }
        using (var jinx = Arena("Jinx", 9000))
        {
            TestAssert.True(jinx.Cast(2, at: new Position2(7400, 7000)), "E casts");
            jinx.Advance(1.0);
            TestAssert.Equal(3, Standing(jinx, "JinxMine").Count, "three chompers");
            Slay(jinx, jinx.Hero);
            jinx.Advance(1.0);
            TestAssert.Equal(3, Standing(jinx, "JinxMine").Count, "they stay when she dies");
            jinx.Advance(3.8);
            TestAssert.Equal(0, Standing(jinx, "JinxMine").Count, "and burst after 5 s");
        }
    }

    [Check("authored312.vi-laser-goes-out-when-she-dies-on-her-run")]
    public static void ViDiesRunning()
    {
        using var match = Arena("Vi", 7700);
        TestAssert.True(match.Cast(3, match.Foe), "R casts");
        TestAssert.True(Until(match, () => Buff(match.Hero, "ViR") is not null, 1) < 1, "she runs");
        var laser = match.Log.EffectCalls.Single(call => call.Name == "Vi_R_Laser_Target.troy").Id;
        Slay(match, match.Hero);
        match.Advance(0.1);
        TestAssert.True(match.Log.Killed.Contains(laser), "the laser is out");
    }

    [Check("authored312.quinn-attacks-after-vault-and-waits-a-second-for-skystrike")]
    public static void QuinnVaultAndSkystrike()
    {
        using (var quinn = Arena("Quinn", 7400))
        {
            TestAssert.True(quinn.Cast(2, quinn.Foe), "E casts");
            TestAssert.True(Until(quinn, () => Buff(quinn.Hero, "QuinnESecond") is not null, 1) < 1, "she leaps back");
            TestAssert.Near(0.41, Until(quinn, () => Buff(quinn.Hero, "QuinnESecond") is null, 3), 0.06, "and is free again at once (Riot: 0.38 to 0.42 s)");
        }
        using (var quinn = Arena("Quinn"))
        {
            TestAssert.True(quinn.Cast(3), "R casts");
            quinn.Advance(0.8);
            TestAssert.False(quinn.Cast(3), "no Skystrike in the first second (V3.06)");
            quinn.Advance(0.4);
            TestAssert.True(quinn.Cast(3), "then it casts");
            quinn.Advance(0.1);
            HasBuff(quinn.Hero, "QuinnRtimeout", false);
        }
    }

    [Check("authored312.the-run-follows-the-speed")]
    public static void RunClips()
    {
        foreach (var (champion, plain, fast, hasted) in new[]
                 {
                     ("Zed", 40.0, 45.0, "Run_Haste"), ("Aatrox", 40.0, 45.0, "Run_Haste"), ("Vi", 14.0, 25.0, "Run2"), ("Lucian", 44.0, 45.0, "Run_Haste"), ("Nami", 80.0, 120.0, "Run2"),
                     ("Thresh", 34.0, 35.0, "Run_Haste"), ("Zac", 34.0, 35.0, "Run_Haste"), ("Quinn", 34.0, 35.0, "Run_Haste"), ("Lissandra", 44.0, 45.0, "Run_Haste"), ("Jinx", 44.0, 45.0, "Run_Fast"), ("MasterYi", 44.0, 45.0, "Run_Fast"),
                 })
        {
            using var match = Arena(champion);
            void Speed(double flat, BuffType type) =>
                match.Runtime.Buffs.AddBuff(match.Hero, "TestSpeed", type, 1.0, match.Hero.NetId, new BuffPayload { MoveSpeedFlat = flat });
            string? Clip() => match.Hero.ScriptAnimationOverrides.GetValueOrDefault("run");
            Speed(plain, BuffType.Aura); match.Advance(0.6);
            TestAssert.True(Clip() is null or "Run", $"{champion}: the plain run ({Clip()})");
            match.Advance(1.0); Speed(fast, BuffType.Aura); match.Advance(0.6);
            TestAssert.True(Clip() is "Run_Fast" or "Run2", $"{champion}: the fast run ({Clip()})");
            match.Advance(1.0); Speed(200, BuffType.Haste); match.Advance(0.6);
            TestAssert.Equal(hasted, Clip(), $"{champion}: with a haste");
            match.Advance(1.0);
            TestAssert.True(Clip() is null or "Run", $"{champion}: the plain run again ({Clip()})");
        }
    }

    [Check("authored312.thresh-souls-come-from-champions-minions-and-monsters-alone")]
    public static void ThreshSouls()
    {
        using var match = Arena("Thresh");
        int Lying() => match.Runtime.World.Entities.Values.Count(unit => unit.Buffs.Any(buff => buff.Name == "ThreshPassiveSoulsDead"));
        foreach (var helper in new[] { "TestCube", "SyndraSphere" })
        {
            var unit = new Entity(match.Runtime.World.Allocate(UnitType.Minion), EntityKind.Monster, UnitType.Minion, Team.Chaos, new Position2(7600, 7000))
                { Name = helper, Health = 1, MaxHealth = 1, Created = true, Visible = true };
            match.Runtime.World.Register(unit);
            Slay(match, unit);
            match.Advance(0.2);
            TestAssert.Equal(0, Lying(), $"{helper} leaves no soul");
        }
        Slay(match, LaneMinion(match, new Position2(7600, 7000), type: MinionType.Siege));
        match.Advance(0.2);
        TestAssert.Equal(1, Lying(), "a siege minion always leaves one");
        var soul = match.Runtime.World.Entities.Values.Single(unit => unit.Buffs.Any(buff => buff.Name == "ThreshPassiveSoulsDead"));
        TestAssert.Equal(0.0, VisibilityRules.TerrainVisionRange(soul), "a soul gives no sight (Riot: mPercentBubbleRadiusMod -1)");
        Slay(match, match.Foe);
        match.Advance(0.2);
        TestAssert.Equal(2, Lying(), "and so does a champion");
    }

    /// <summary>Riot's 3.12 replays: a dance, a taunt or a joke calls a shadow in front of a standing Zed, a laugh does not; one in 3 s, gone when he moves.</summary>
    // 3.12 replays: the attack's spell is chosen by the distance and named before the attack leaves.
    [Check("authored312.thresh-attacks-with-the-spell-of-the-distance")]
    public static void ThreshAttacks()
    {
        using var match = Arena("Thresh", 7200);
        foreach (var (at, spell) in new[] { (7200.0, "ThreshBasicAttack1S"), (7420.0, "ThreshBasicAttack1M"), (7520.0, "ThreshBasicAttack1L"), (7200.0, "ThreshBasicAttack1S") })
        {
            Bare(match.Foe, at);
            match.Hero.AttackCooldown = 0;
            Attack(match, match.Foe, 1.6);
            TestAssert.Equal(ProtocolEncoding.HashString(spell), match.Log.Casts[^1].SpellHash, $"the attack at {at - 7000}");
        }
    }

    // 3.12 replays: these four play their attacks in turn; every critical attack is in a slot from 73 on (68 is a fifth attack).
    [Check("authored312.attacks-in-turn-and-critical-slots")]
    public static void AttackSlotsOnTheWire()
    {
        foreach (var (champion, normal, critical) in new[]
                 {
                     ("Jinx", new[] { 64, 65, 66, 67, 68, 69, 64 }, new[] { 73, 74, 75, 76, 77, 78, 73 }), ("Lucian", [64, 65, 64], [73, 74, 73]),
                     ("Zac", [64, 65, 64], [73, 73, 73]), ("Aatrox", [64, 65], [73, 73]),
                 })
        foreach (var crit in new[] { false, true })
        {
            using var match = Arena(champion, 7150);
            var wire = Observe(match, Team.Order, match.Hero);
            var units = new Amberline.Network.Protocol.Patch150Units();
            Amberline.Network.Sessions.MatchRuntimeNetwork.Configure150(units, match.Runtime);
            if (crit)
                match.Runtime.Buffs.AddBuff(match.Hero, "TestCritChance", BuffType.Internal, 60.0, match.Hero.NetId, new BuffPayload { CritChance = 1.0 });
            match.Advance(0.3);
            var slots = new List<int>();
            foreach (var _ in normal)
            {
                var from = wire.Packets.Count;
                match.Hero.AttackCooldown = 0;
                TestAssert.True(match.Runtime.Combat.QueueBasicAttack(match.Hero, match.Foe, new Amberline.Simulation.Combat.AttackRolls(crit ? 0.0 : 1.0, 1.0, 1.0)), "attack queued");
                match.Advance(0.9);
                match.Hero.AttackTarget = null;
                var packet = wire.Packets.Skip(from).Select(item => Amberline.Network.Protocol.Patch312Wire.ToClient(item.Packet.Channel, item.Packet.Plaintext.Span, units)!).First(p => p is [0x0C or 0x1A, ..]);
                slots.Add(packet[14]);
            }
            TestAssert.Equal(string.Join(" ", crit ? critical : normal), string.Join(" ", slots), $"{champion}{(crit ? " critical" : "")}");
        }
    }

    [Check("authored312.mafia-jinx-dances-to-her-music")]
    public static void JinxDanceMusic()
    {
        foreach (var skin in new[] { 0, 1 })
        {
            using var match = Arena("Jinx");
            match.Hero.SkinId = skin;
            bool Music() => match.Hero.Buffs.Any(buff => buff.Name == "JinxDanceSfx");
            void Emote(ChampionEmote emote) { match.Runtime.Spells.RunEmote(match.Hero, emote); match.Advance(0.3); }
            Emote(ChampionEmote.Dance);
            TestAssert.Equal(skin == 1, Music(), $"skin {skin}: the dance");
            if (skin == 0) continue;
            match.Advance(5.0);
            TestAssert.True(Music(), "it goes on while she dances");
            match.Hero.Position = new Position2(match.Hero.Position.X + 50, match.Hero.Position.Z);
            match.Advance(0.4);
            TestAssert.True(!Music(), "it ends when she moves");
            Emote(ChampionEmote.Dance); Emote(ChampionEmote.Laugh);
            TestAssert.True(!Music(), "and with another emote");
            Emote(ChampionEmote.Dance);
            match.Hero.AttackCooldown = 0;
            Attack(match, match.Foe, 0.5);
            TestAssert.True(!Music(), "and with an attack");
        }
    }

    [Check("authored312.zed-emotes-call-a-shadow")]
    public static void ZedEmotes()
    {
        using var match = Arena("Zed");
        Entity[] Shadows() => match.Runtime.World.Entities.Values.Where(unit => unit.Alive && unit.StatCharacterName == "ZedShadow").ToArray();
        void Emote(ChampionEmote emote) { match.Runtime.Spells.RunEmote(match.Hero, emote); match.Advance(0.1); }
        Emote(ChampionEmote.Laugh);
        TestAssert.Equal(0, Shadows().Length, "a laugh calls none");
        Emote(ChampionEmote.Taunt);
        TestAssert.Equal("Taunt_KG", match.Hero.ScriptAnimationOverrides.GetValueOrDefault("taunt"), "the clip of the taunt");
        var first = Shadows().Single();
        double Along() => Shadows().Single().Facing.X * match.Hero.Facing.X + Shadows().Single().Facing.Z * match.Hero.Facing.Z;
        TestAssert.True(Along() > 0.99, "a taunt's shadow faces the way he faces");
        match.Advance(1.0);
        TestAssert.True(!match.Hero.ScriptAnimationOverrides.ContainsKey("taunt"), "the taunt has its own clip again");
        Emote(ChampionEmote.Dance);
        TestAssert.Equal(first.NetId, Shadows().Single().NetId, "none within 3 s of the last one");
        match.Advance(2.0); Emote(ChampionEmote.Dance);
        TestAssert.True(Shadows().Single().NetId != first.NetId, "the next one takes its place");
        TestAssert.True(Along() < -0.99, "a dance's shadow faces the other way");
        match.Advance(3.1); Emote(ChampionEmote.Joke);
        TestAssert.True(Along() > 0.99, "a joke's shadow faces the way he faces");
        match.Hero.Position = new Position2(match.Hero.Position.X + 50, match.Hero.Position.Z);
        match.Advance(0.4);
        TestAssert.Equal(0, Shadows().Length, "it goes when he moves");
    }
}

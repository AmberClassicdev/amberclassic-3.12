using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Network.Protocol;
using Amberline.Simulation;
using Amberline.Scripting.BuildingBlocks;
using Amberline.Scripting.BuildingBlocks.Runtime;
using Amberline.Simulation.Spells.Bb;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Bugs the patch notes from 1.0.0.151 to 3.12 say were fixed, played on the server.</summary>
public static class Fixes312Checks
{
    private static Match Arena(string champion, string foe, double gap)
    {
        var match = new Match(champion, foeChampion: foe);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7000 + gap, 7000);
        for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = match.Foe.SpellRanks[slot] = 1;
        match.Refill();
        match.Advance(0.3);
        return match;
    }

    private static bool Holds(Entity unit, string name) => unit.Buffs.Any(buff => string.Equals(buff.Name, name, StringComparison.OrdinalIgnoreCase));

    // V3.10: "Fixed a bug where cooldown reduction allowed it to be rapidly toggled".
    [Check("scripting.fixes-312-karthus-defile-waits-half-a-second-whatever-his-cooldown-reduction")]
    public static void Defile()
    {
        using var match = Arena("Karthus", "Sivir", 300);
        match.Hero.CooldownMod = -0.4;
        TestAssert.True(match.Cast(2), "Defile casts");
        match.Advance(0.04);
        var left = match.Hero.SpellCooldowns[2];
        TestAssert.True(left is > 0.4 and <= 0.5, $"half a second, got {left:0.00}");
    }

    // V3.9: "Will now jump when active on a zombified champion". The server already did.
    [Check("scripting.fixes-312-malefic-visions-jumps-off-a-zombie")]
    public static void Visions()
    {
        using var match = Arena("Malzahar", "Karthus", 300);
        var minion = LaneMinion(match, new Position2(7500, 7000));
        TestAssert.True(match.Cast(2, match.Foe), "Malefic Visions casts");
        match.Advance(0.6);
        TestAssert.True(Holds(match.Foe, "AlZaharMaleficVisions"), "on Karthus");
        match.Foe.Health = 1;
        match.Advance(1.0);
        TestAssert.True(Holds(minion, "AlZaharMaleficVisions"), "it jumps to the minion");
    }

    // V3.5: "Fixed a bug where Crystallize could stop uninterruptible movement abilities such as Unstoppable Force".
    [Check("scripting.fixes-312-the-wall-does-not-stop-an-unstoppable-force")]
    public static void Wall()
    {
        using var match = Arena("Anivia", "Malphite", 900);
        TestAssert.True(match.Cast(1, at: new Position2(7500, 7000)), "Crystallize casts");
        match.Advance(0.05);
        TestAssert.True(match.Cast(3, match.Hero, match.Foe), "Unstoppable Force casts");
        var charged = false;
        var pushed = false;
        for (var step = 0; step < 45; step++)
        {
            match.Advance(1.0 / 30.0);
            charged |= Holds(match.Foe, "UnstoppableForceMarker");
            pushed |= Holds(match.Foe, "GlobalWallPush");
        }
        TestAssert.True(charged, "Malphite charges");
        TestAssert.True(!pushed, "the wall does not push him");
        TestAssert.True(Math.Abs(match.Foe.Position.X - 7000) < 200, $"he lands on her, at {match.Foe.Position.X:0}");
    }

    // V3.6: "No longer expends Visionary if the target dies before Consume resolves".
    [Check("scripting.fixes-312-consume-keeps-visionary-when-its-target-dies")]
    public static void ConsumeKeepsVisionary()
    {
        foreach (var dies in new[] { true, false })
        {
            using var match = new Match("Nunu", foeChampion: "Sivir");
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(7200, 7100);
            match.Foe.MaxHealth = match.Foe.Health = 5000;
            match.Learn(5);
            var prey = LaneMinion(match, new Position2(7150, 7000));
            match.Hero.AttackTarget = match.Foe.NetId;
            for (var step = 0; step < 200 && Buff(match.Hero, "Visionary") is null; step++) match.Advance(0.1);
            TestAssert.True(Buff(match.Hero, "Visionary") is not null, "five attacks give Visionary");
            match.Hero.AttackTarget = null;
            match.Advance(1.5);
            match.Refill();
            var mana = match.Hero.Mana;
            prey.MaxHealth = prey.Health = 300;
            TestAssert.True(match.Cast(0, prey), "Consume");
            match.Advance(0.1);
            if (dies) match.Runtime.Combat.ApplyHit(match.Foe.NetId, prey.NetId, 9999, DamageType.True, DamageSourceKind.Raw);
            match.Advance(1.0);
            TestAssert.False(prey.Alive, "the minion is dead");
            TestAssert.Equal(dies, Buff(match.Hero, "Visionary") is not null, "Visionary is kept only when Consume did not resolve");
            TestAssert.Near(mana, match.Hero.Mana, 0.5, "and Consume is free with it");
            TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
        }
    }

    // V3.10: "Bug Fix: Voidlings repeatedly switching targets when more than one is affected by Malefic Visions".
    [Check("scripting.fixes-312-voidlings-keep-to-one-of-two-malefic-visions")]
    public static void VoidlingsKeepTheirTarget()
    {
        using var match = new Match("Malzahar", foeChampion: "Sivir");
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7500, 7000);
        match.Foe.MaxHealth = match.Foe.Health = 30000;
        var minion = LaneMinion(match, new Position2(7400, 7250));
        minion.MaxHealth = minion.Health = 90000;
        match.Learn(5);
        List<Entity> Voidlings() => match.Runtime.World.Entities.Values.Where(entity => entity.Alive && Buff(entity, "AlZaharVoidling") is not null).ToList();
        for (var cast = 0; cast < 12 && Voidlings().Count == 0; cast++)
        {
            match.Refill();
            match.Cast(0, at: new Position2(6500, 7600));
            match.Advance(1.2);
        }
        TestAssert.True(Voidlings().Count > 0, "a voidling");
        match.Refill();
        TestAssert.True(match.Cast(2, match.Foe), "Malefic Visions on the foe");
        match.Advance(0.6);
        match.Refill();
        TestAssert.True(match.Cast(2, minion), "and on the minion");
        match.Advance(0.8);
        for (var step = 0; step < 8; step++)
        {
            TestAssert.True(Voidlings().All(voidling => voidling.AttackTarget == minion.NetId), "they stay on the last one");
            match.Advance(0.25);
        }
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
    }

    // V3.9: Agony's Embrace showed its shield "when Evelynn hit only spell-shielded targets".
    [Check("scripting.fixes-312-agonys-embrace-gives-no-shield-for-a-spell-shielded-champion")]
    public static void EvelynnShield()
    {
        foreach (var shielded in new[] { true, false })
        {
            using var match = new Match("Evelynn", foeChampion: "Sivir");
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(7400, 7000);
            match.Learn(5);
            match.Refill();
            for (var slot = 0; slot < 4; slot++) match.Foe.SpellRanks[slot] = 3;
            match.Foe.Mana = match.Foe.MaxMana;
            if (shielded) TestAssert.True(match.Cast(2, caster: match.Foe), "Spell Shield");
            match.Advance(0.1);
            TestAssert.True(match.Cast(3, at: match.Foe.Position), "Agony's Embrace");
            match.Advance(1.0);
            TestAssert.Equal(!shielded, Buff(match.Hero, "EvelynnRShield") is not null, "her shield");
            TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
        }
    }

    // V3.7: Flurry "will display the current stacks remaining"; the buff and its two stacks as the 3.12 replays send them.
    [Check("scripting.fixes-312-flurry-shows-the-attacks-left")]
    public static void FlurryStacks()
    {
        using var match = new Match("LeeSin", foeChampion: "Sivir");
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7150, 7000);
        match.Learn(5);
        match.Refill();
        int Shown() => match.Hero.Buffs.Where(buff => buff.Name == "blindmonkpassive_cosmetic").Sum(buff => buff.Stacks);
        TestAssert.True(match.Cast(1, match.Hero), "Safeguard");
        match.Advance(0.1);
        TestAssert.Equal(2, Shown(), "two attacks at the cast");
        match.Hero.AttackTarget = match.Foe.NetId;
        var seen = new List<int>();
        for (var step = 0; step < 80; step++)
        {
            match.Advance(Step);
            if (seen.Count == 0 || seen[^1] != Shown()) seen.Add(Shown());
        }
        TestAssert.Equal("2,1,0", string.Join(",", seen), "one less at each attack");
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
    }

    // V3.8: Heroic Charge's rewrite, as 13 casts of a 3.11 replay show it: 1600 to the target whatever her movement speed, then a push at 1400 under a
    // visible PoppyEPushEnemy, stopped at a wall on a multiple of 50 units, with the second damage and the stun as it stops.
    [Check("scripting.fixes-312-heroic-charge-is-the-rewrite-of-v3-8")]
    public static void HeroicCharge()
    {
        foreach (var faster in new[] { false, true })
        {
            using var match = Arena("Poppy", "Sivir", 480);
            var walk = match.Hero.Speed;
            if (faster)
            {
                TestAssert.True(match.Cast(1, match.Hero), "Paragon of Demacia");
                match.Advance(0.3);
                TestAssert.True(match.Hero.Speed > walk + 40, "she walks faster");
            }
            TestAssert.True(match.Cast(2, match.Foe), "Heroic Charge");
            var reached = 0.0;
            var pushed = false;
            for (var time = Step; time < 1.2; time += Step)
            {
                match.Advance(Step);
                if (reached == 0.0 && Holds(match.Foe, "PoppyEPushEnemy")) reached = time;
                pushed |= match.Foe.Buffs.Any(buff => buff.Name == "PoppyEPushEnemy" && buff.Type == BuffType.Knockback);
            }
            TestAssert.True(reached is > 0.23 and < 0.42, $"480 units at 1600, one champion tick ahead, got {reached:0.00} s");
            TestAssert.True(pushed, "the push is a knockback");
            TestAssert.True(match.Foe.Position.X - match.Hero.Position.X is > 50 and < 100, "she ends behind her target");
            TestAssert.False(match.Foe.Buffs.Any(buff => buff.Type == BuffType.Stun), "no wall, no stun");
            TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
        }
    }

    // V3.01: Pix's bolts, 9 + 12 per two levels in all; 3, 7, 11 and 15 a bolt at levels 1, 3, 5 and 7 of a 3.12 replay.
    [Check("scripting.fixes-312-pix-deals-nine-plus-twelve-per-two-levels")]
    public static void Pix()
    {
        foreach (var (level, total) in new[] { (1, 9.0), (4, 21.0), (7, 45.0), (18, 105.0) })
        {
            using var match = Arena("Lulu", "Sivir", 300);
            match.Hero.Level = level;
            match.Hero.AttackTarget = match.Foe.NetId;
            var buff = match.Hero.Buffs;
            for (var step = 0; step < 45; step++) match.Advance(Step);
            TestAssert.Near(total, buff.First(item => item.Name == "LuluPassive").Payload.TooltipValue1, 1e-3, $"the tooltip at level {level}");
            var bolts = HitsOn(match, "Foe").Where(hit => hit.Kind == "Proc").Take(3).ToList();
            TestAssert.Equal(3, bolts.Count, "three bolts");
            TestAssert.Near(total, bolts.Sum(hit => hit.Raw), 1e-3, $"their damage at level {level}");
        }
    }

    // V3.02: Fury of the Sands lengthens Nasus' other spells by 100 while it lasts; three 3.12 replays send 800 and 750, then 700 and 650.
    [Check("scripting.fixes-312-nasus-reaches-farther-during-his-ultimate")]
    public static void NasusReach()
    {
        using var match = Arena("Nasus", "Sivir", 750);
        TestAssert.True(match.Cast(3), "Fury of the Sands");
        match.Advance(0.5);
        TestAssert.Near(800, match.Hero.SpellSlotRanges[1], 1e-3, "Wither during it");
        TestAssert.Near(750, match.Hero.SpellSlotRanges[2], 1e-3, "Spirit Fire during it");
        TestAssert.True(match.Cast(1, match.Foe), "Wither at 750 during it");
        for (var step = 0; step < 330; step++) match.Advance(0.05);
        TestAssert.Near(700, match.Hero.SpellSlotRanges[1], 1e-3, "Wither after it");
        TestAssert.Near(650, match.Hero.SpellSlotRanges[2], 1e-3, "Spirit Fire after it");
    }

    // "[client text]" (3.12 tooltip). The storm lasts 5 s at rank 3, long enough for six.
    [Check("scripting.fixes-312-slicing-maelstrom-takes-a-champion-three-times")]
    public static void Maelstrom()
    {
        using var match = Arena("Kennen", "Sivir", 300);
        match.Learn(5);
        TestAssert.True(match.Cast(3), "Slicing Maelstrom");
        match.Advance(6);
        TestAssert.Equal(3, HitsOn(match, "Foe").Count(hit => Math.Abs(hit.Raw - 210) < 1), "bolts on a champion alone");
    }

    // Ten daggers share the 750 of the tooltip; a cast can start anywhere in the quarter second between two expiry passes.
    [Check("scripting.fixes-312-death-lotus-throws-ten-daggers-at-one-champion")]
    public static void DeathLotus()
    {
        for (var phase = 0; phase < 8; phase++)
        {
            using var match = Arena("Katarina", "Sivir", 300);
            match.Learn(5);
            for (var step = 0; step < phase; step++) match.Advance(Step);
            TestAssert.True(match.Cast(3), "Death Lotus");
            match.Advance(4);
            TestAssert.Equal(10, HitsOn(match, "Foe").Count(hit => Math.Abs(hit.Raw - 75) < 1), $"daggers, {phase} frames later");
        }
    }

    // The caster of the buff that deals the damage is the enemy: the recap named the spell he has in the same slot (Fiora's lunge was Ezreal's Mystic Shot).
    [Check("scripting.fixes-312-the-recap-names-the-attackers-own-spell")]
    public static void DashRecap()
    {
        foreach (var (champion, slot) in new[] { ("Fiora", 0), ("Fizz", 0), ("Irelia", 0), ("Maokai", 1), ("MonkeyKing", 2), ("Mordekaiser", 2), ("Mordekaiser", 3) })
        {
            using var match = Arena(champion, "Ezreal", 400);
            match.Foe.Health = 5;
            TestAssert.True(match.Cast(slot, match.Foe), $"{champion} casts");
            match.Advance(1.5);
            var recap = match.Runtime.Combat.GetLastDeathRecap(match.Foe.NetId);
            TestAssert.True(recap is not null, $"{champion} kills him");
            var spell = Amberline.Simulation.Combat.DeathRecapOrigin.ChampionSpell(match.Hero, slot, 1);
            TestAssert.True(recap!.Records.Any(row => row.Origin == spell), $"{champion}'s own spell is in the recap");
            TestAssert.True(recap.Records.All(row => row.Origin != Amberline.Simulation.Combat.DeathRecapOrigin.ChampionSpell(match.Foe, slot, 1)),
                $"{champion}: none of the victim's own spells");
        }
    }

    // The whirlwind flies from where it was cast to where the player aimed, whatever the direction.
    [Check("scripting.fixes-312-howling-gale-flies-where-it-was-aimed")]
    public static void Gale()
    {
        foreach (var (x, z) in new[] { (350, 0), (-350, 0), (0, 350), (0, -350), (300, 180), (340, 80) })
        {
            using var match = Arena("Janna", "Ezreal", 350);
            match.Foe.Position = new Position2(7000 + x, 7000 + z);
            TestAssert.True(match.Cast(0, at: match.Foe.Position), "Howling Gale charges");
            match.Advance(1.2);
            TestAssert.True(match.Cast(0), "and is released");
            match.Advance(2);
            TestAssert.True(HitsOn(match, "Foe").Any(hit => hit.Raw > 0), $"it strikes the enemy at {x}, {z}");
        }
    }

    // Replays: 1.03 at rank one, for the three seconds of the mark. The attack logged after it ended is the plain one.
    [Check("scripting.fixes-312-cutthroat-raises-the-damage-talon-deals")]
    public static void Cutthroat()
    {
        double Blade(bool marked)
        {
            using var match = Arena("Talon", "Ezreal", 150);
            if (marked) { TestAssert.True(match.Cast(2, match.Foe), "Cutthroat is cast"); match.Advance(1); match.Refill(); }
            TestAssert.True(match.Cast(1, at: match.Foe.Position), "Rake is cast");
            match.Advance(0.6);
            return HitsOn(match, "Foe").First(hit => hit.Kind == "SpellAoe").Dealt;
        }
        TestAssert.Near(1.03, Blade(true) / Blade(false), 1e-3, "the mark adds three percent at rank one");
    }

    // Patch notes V3.9: Burnout scales with Shyvana's own attack damage in Dragon Form. The Ezreal struck has no bonus attack damage.
    [Check("scripting.fixes-312-burnout-in-dragon-form-reads-shyvana")]
    public static void Burnout()
    {
        double Burn(int item)
        {
            using var match = Arena("Shyvana", "Ezreal", 200);
            if (item != 0) match.Hero.Inventory = [new InventorySlot(item), null, null, null, null, null];
            match.Advance(0.3);
            match.Hero.Mana = match.Hero.MaxMana;
            TestAssert.True(match.Cast(3, at: match.Foe.Position), "Dragon's Descent is cast");
            match.Advance(1.5);
            var before = HitsOn(match, "Foe").Count;
            TestAssert.True(match.Cast(1), "Burnout is cast");
            match.Advance(0.5);
            return HitsOn(match, "Foe").Skip(before).First(hit => hit.Kind == "SpellAoe").Raw;
        }
        TestAssert.Near(25, Burn(0), 0.1, "rank one");
        TestAssert.Near(25 + 0.2 * 45, Burn(1038), 0.1, "a fifth of the 45 attack damage of a B. F. Sword");
    }

    // Patch notes V3.02: a minion out of sight counts for Slice, so Dice is ready, and takes the damage.
    [Check("scripting.fixes-312-slice-counts-a-minion-out-of-sight")]
    public static void SliceUnseen()
    {
        using var match = Arena("Renekton", "Ezreal", 3000);
        var minion = LaneMinion(match, new Position2(7200, 7000));
        minion.StealthHidden = true;
        TestAssert.False(match.Runtime.Spells.CanSeeTarget(match.Hero, minion), "Renekton does not see it");
        TestAssert.True(match.Cast(2, at: new Position2(7400, 7000)), "Slice is cast");
        match.Advance(0.7);
        TestAssert.True(Buff(match.Hero, "RenektonSliceAndDiceDelay") is not null, "Dice is ready");
    }

    // Patch notes V3.03: an attack with Nether Blade on spends Muramana's mana once.
    [Check("scripting.fixes-312-nether-blade-triggers-muramana-once")]
    public static void NetherBladeMuramana()
    {
        using var match = Arena("Kassadin", "Ezreal", 100);
        match.Hero.Inventory = [new InventorySlot(3042), null, null, null, null, null];
        match.Advance(0.3); match.Refill();
        TestAssert.True(match.Cast(1), "Nether Blade is cast");
        ScriptBuff(match.Runtime, match.Hero, "Muramana", 25000);
        match.Hero.AttackTarget = match.Foe.NetId;
        match.Advance(0.9);
        TestAssert.Equal(1, HitsOn(match, "Foe").Count(hit => hit.Kind == "Basic" && hit.Raw > 0), "one attack");
        TestAssert.Equal(1, HitsOn(match, "Foe").Count(hit => hit.Kind == "Proc"), "one strike of Muramana");
    }

    // Warpath raises Hecarim's attack damage between the start and the landing of Devastating Charge's swing: the difference is not taken off the hit.
    [Check("scripting.fixes-312-devastating-charge-hits-for-its-whole-damage")]
    public static void DevastatingCharge()
    {
        using var match = Arena("Hecarim", "Ezreal", 700);
        match.Hero.Level = 18;
        match.Module.Router!.OnLevelChanged(match.Hero);
        match.Runtime.HeroStats.Refresh(match.Hero, push: false);
        match.Advance(0.3);
        var calm = match.Hero.AttackDamage;
        TestAssert.True(match.Cast(2), "Devastating Charge casts");
        match.Hero.AttackTarget = match.Foe.NetId;
        var bonus = 0.0;
        for (var step = 0; step < 120 && HitsOn(match, "Foe").Count == 0; step++)
        {
            bonus = match.Hero.AttackDamage - calm;
            match.Advance(1.0 / 30.0);
        }
        var hit = HitsOn(match, "Foe").First();
        TestAssert.True(bonus > 0, "Warpath turns the charge's speed into attack damage");
        TestAssert.True(hit.Raw >= 40 + bonus / 2 - 0.01, $"at least 40 and half of his {bonus:0.0} bonus attack damage, got {hit.Raw:0.0}");
    }

    // The throws of the 3.12 replays: length, seconds and facing kept (0x61, 1 keeps it).
    [Check("scripting.fixes-312-throws-go-as-far-and-as-long-as-in-the-replays")]
    public static void Throws()
    {
        foreach (var (champion, buff, length, seconds, keeps) in new[]
                 {
                     ("JarvanIV", "JarvanIVDragonStrikePH2", 75.0, 0.75, true), ("Riven", "RivenKnockback", 75.0, 0.5, true), ("Zyra", "ZyraBrambleZoneKnockUp", 60.0, 1.0, true),
                     ("Nautilus", "NautilusKnockUp", 75.0, 75.0 / 80.0, true), ("Chogath", "RuptureLaunch", 10.0, 1.0, true), ("Blitzcrank", "PowerFistSlow", 80.0, 80.0 / 90.0, true),
                 })
        {
            using var match = Arena(champion, "Ezreal", 200);
            var from = match.Foe.Position;
            match.Runtime.Spells.UnitScripts!.Buffs!.Add(new BbBuffRequest(match.Foe, match.Hero, buff, (int)BbBuffAddType.BUFF_REPLACE_EXISTING,
                (int)Amberline.Core.Buffs.BuffType.Stun, 1, 1.5, 0.0, false, new BbTable()));
            var move = match.Foe.ForcedMove;
            TestAssert.True(move is not null, $"{buff} throws the unit");
            var flown = Math.Sqrt(Math.Pow(move!.Destination.X - from.X, 2) + Math.Pow(move.Destination.Z - from.Z, 2));
            TestAssert.Near(length, flown, 2.5, $"{buff}: length");
            TestAssert.Near(seconds, flown / move.Speed, 0.03, $"{buff}: seconds in the air");
            TestAssert.Equal(keeps, Amberline.Network.Protocol.DashFacing150.Keeps(move), $"{buff}: keeps its facing");
        }
    }

    // The marks of passive and ranked spells that Riot's 3.12 server hides from the buff bar (isHidden, every add of the replays).
    [Check("scripting.fixes-312-the-marks-riot-hides-stay-off-the-buff-bar")]
    public static void HiddenMarks()
    {
        foreach (var (champion, buff) in new[]
                 {
                     ("Ashe", "ArchersMark"), ("Darius", "DariusAxeGrabArmorPen"), ("Fiora", "FioraRiposteBuff"), ("Fizz", "FizzPassiveDisplayIcon"),
                     ("Gangplank", "RaiseMorale"), ("Irelia", "IreliaHitenStyle"), ("Kassadin", "NetherBlade"), ("MissFortune", "MissFortunePassive"),
                     ("Teemo", "ToxicShot"), ("Tristana", "DetonatingShot"), ("Varus", "VarusW"), ("Vayne", "VayneSilveredBolts"),
                 })
        {
            using var match = Arena(champion, "Ezreal", 1000);
            for (var slot = 0; slot < 4; slot++) match.Module.OnRankUp(match.Runtime.Spells, match.Hero, slot, 1);
            match.Advance(0.5);
            var mark = match.Hero.Buffs.FirstOrDefault(held => string.Equals(held.Name, buff, StringComparison.OrdinalIgnoreCase));
            TestAssert.True(mark is not null, $"{champion} holds {buff}");
            TestAssert.Equal((byte)1, mark!.HiddenOnClientByte, $"{buff} is hidden");
        }
    }

    // The clips the 3.12 server plays on the caster (0xAD of the replays): name and seconds the clip is scaled to.
    [Check("scripting.fixes-312-the-clips-of-the-replays-are-played")]
    public static void Clips()
    {
        var akali = Played("Akali", match => { match.Cast(1, match.Hero); match.Advance(1.5); match.Cast(0, match.Foe); match.Advance(1); });
        TestAssert.True(akali.Any(clip => clip is { Name: "Spell1", Seconds: 0.35 }), "Mark of the Assassin out of the stealth: " + Text(akali));
        var open = Played("Akali", match => { match.Cast(0, match.Foe); match.Advance(1); });
        TestAssert.True(open.All(clip => clip.Name != "Spell1"), "Mark of the Assassin in the open: " + Text(open));
        var viktor = Played("Viktor", match => { match.Cast(3, match.Foe); match.Advance(1); });
        TestAssert.True(viktor.Any(clip => clip.Name == "Spell4_BotUnder"), "Chaos Storm: " + Text(viktor));
        var nocturne = Played("Nocturne", match => { match.Cast(3, match.Foe); match.Advance(1); match.Cast(3, match.Foe); match.Advance(1); });
        TestAssert.True(nocturne.Any(clip => clip.Name == "Spell4"), "Paranoia's dash: " + Text(nocturne));
        var irelia = Played("Irelia", match => { match.Cast(3, match.Foe); match.Advance(1); });
        TestAssert.True(irelia.Any(clip => clip is { Name: "Spell4", Seconds: 0.75 }), "Transcendent Blades: " + Text(irelia));
        var heimerdinger = Played("Heimerdinger", match => { match.Cast(3, match.Hero); match.Advance(1); });
        TestAssert.True(heimerdinger.Any(clip => clip is { Name: "Spell3", Seconds: 0.75 }), "UPGRADE!!!: " + Text(heimerdinger));
        var sejuani = Played("Sejuani", match => { match.Cast(1, match.Hero); match.Hero.AttackTarget = match.Foe.NetId; match.Advance(8); });
        var (flail, blank) = (sejuani.First(clip => clip.Name == "Flail_Loop2").At, sejuani.First(clip => clip.Name == "blank").At);
        TestAssert.Near(5.3, blank - flail, 0.2, "blank comes a second after the end of the flail: " + Text(sejuani));
    }

    // Replays: the charge hits at any moment, so no champion on its way is passed through, whatever the distance.
    [Check("scripting.fixes-312-arctic-assault-never-runs-through-a-champion")]
    public static void ArcticAssaultHits()
    {
        foreach (var gap in new[] { 200.0, 300, 420, 540, 640 })
        {
            using var match = Arena("Sejuani", "Garen", gap);
            var before = match.Foe.Health;
            match.Cast(0, null, null, match.Foe.Position);
            match.Advance(1);
            TestAssert.True(match.Foe.Health < before - 20, $"hit from {gap}: {before} to {match.Foe.Health}");
        }
    }

    // The 3.12 client counts a slot's charges itself: it takes one off at each cast and refuses the cast at zero until S2C_AmmoUpdate gives one back. Replays 3.11 to
    // 3.13: the packet at the rank-up and at each charge regained, never at the cast, and never the buff that counts them on the server.
    [Check("scripting.fixes-312-the-client-is-told-of-every-charge")]
    public static void Charges()
    {
        var failures = new List<string>();
        foreach (var (champion, slot, seconds, buff) in new[]
                 {
                     ("Akali", 3, 30.0, "AkaliShadowDance"), ("Corki", 3, 12, "MissileBarrage"), ("Teemo", 3, 35, "TeemoMushrooms"), ("Zyra", 1, 17 * 0.96, "ZyraSeedCharge"),
                     ("Heimerdinger", 0, 25 * 0.9, "HeimerdingerTurretReady"),
                 })
        {
            using var match = new Match(champion, foeChampion: "Garen");
            var wire = Observe(match, Team.Order, match.Hero);
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(7300, 7000);
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            match.Advance(0.3);
            match.Learn(1);
            for (var index = 0; index < 4; index++) match.Module.Router!.RunLevelUpSpell(match.Hero, index);
            match.Refill();
            match.Advance(0.3);
            List<(double At, int Count, float Left, float Total)> Told() => wire.Packets.Select(entry => (entry.At, Bytes: entry.Packet.Plaintext.ToArray()))
                .Where(entry => entry.Bytes.Length == 28 && entry.Bytes[0] == SpellPackets.Extended312Opcode && BitConverter.ToUInt16(entry.Bytes, 5) == SpellPackets.AmmoUpdate312 &&
                    BitConverter.ToInt32(entry.Bytes, 8) == slot)
                .Select(entry => (entry.At, BitConverter.ToInt32(entry.Bytes, 12), BitConverter.ToSingle(entry.Bytes, 20), BitConverter.ToSingle(entry.Bytes, 24))).ToList();
            string All() => string.Join(", ", Told().Select(entry => $"{entry.At:0.0} {entry.Count} {entry.Left:0.0}/{entry.Total:0.0}"));
            if (Told() is not [.., (_, 1, _, _)]) { failures.Add($"{champion}: no charge at the rank ({All()})"); continue; }
            var known = Told().Count;
            if (!match.Cast(slot, match.Foe) && !match.Cast(slot, at: match.Foe.Position)) { failures.Add($"{champion}: not cast"); continue; }
            match.Advance(0.9);
            if (Told().Skip(known).Any(entry => entry.Count != 0)) failures.Add($"{champion}: told at the cast ({All()})");
            known = Told().Count;
            match.Advance(seconds + 1.5);
            if (Told().Skip(known).All(entry => entry.Count != 1)) failures.Add($"{champion}: the charge is back untold ({All()})");
            if (Told().Max(entry => entry.Total) is var total && Math.Abs(total - seconds) > 0.1) failures.Add($"{champion}: {total} s a charge ({All()})");
            if (wire.Packets.Any(entry => SpellPackets.TryReadBuffAdd(entry.Packet.Plaintext.Span, out var add) && add.BuffNameHash == SpellPackets.BuffNameHash(buff)))
                failures.Add($"{champion}: {buff} told");
        }
        TestAssert.True(failures.Count == 0, string.Join(" / ", failures));
    }

    // Boomerang Blade aims with its missile (TargettingType 5): type 1, a point, 88 of 88 in the 3.11 to 3.13 replays.
    [Check("scripting.fixes-312-boomerang-blade-tells-where-sivir-aims")]
    public static void SivirAims()
    {
        using var match = new Match("Sivir", foeChampion: "Garen");
        var wire = Observe(match, Team.Order, match.Hero);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7700, 7000);
        match.Advance(0.3);
        match.Learn(1);
        match.Refill();
        var from = wire.Packets.Count;
        TestAssert.True(match.Cast(0, at: match.Foe.Position), "Q casts");
        match.Advance(0.1);
        var aims = wire.Packets.Skip(from).Select(entry => entry.Packet.Plaintext.ToArray()).Where(bytes => bytes.Length == 24 &&
            bytes[0] == SpellPackets.Extended312Opcode && BitConverter.ToUInt16(bytes, 5) == SpellPackets.UnitSetLookAt312 &&
            BitConverter.ToUInt32(bytes, 1) == match.Hero.NetId).Select(bytes => bytes[7]).ToList();
        TestAssert.Equal("1", string.Join(" ", aims), "one aim, at a point");
    }

    // A counter buff (type 26) goes out with a count of 1 and its number in NPC_BuffUpdateNumCounter: 361 adds in the 3.11 to 3.13 replays.
    [Check("scripting.fixes-312-counter-buffs-carry-their-number-apart")]
    public static void Counters()
    {
        static List<int> Numbers(WireCapture wire, string buff)
        {
            var numbers = new List<int>();
            var slot = -1;
            foreach (var entry in wire.Packets)
            {
                var bytes = entry.Packet.Plaintext.ToArray();
                if (SpellPackets.TryReadBuffAdd(bytes, out var add) && add.BuffNameHash == SpellPackets.BuffNameHash(buff))
                {
                    TestAssert.Equal(26, (int)add.BuffType, $"{buff}: type");
                    TestAssert.Equal(1, (int)add.Count, $"{buff}: count");
                    slot = add.Slot;
                }
                else if (bytes.Length == 12 && bytes[0] == SpellPackets.Extended312Opcode && BitConverter.ToUInt16(bytes, 5) == SpellPackets.BuffCounter312 && bytes[7] == slot)
                    numbers.Add(BitConverter.ToInt32(bytes, 8));
            }
            return numbers;
        }

        using (var match = Arena("Graves", "Garen", 300))
        {
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            var wire = Observe(match, Team.Order, match.Hero);
            match.Hero.HeroAutoAcquire = true;
            match.Advance(14);
            var numbers = Numbers(wire, "GravesPassiveGrit").Distinct().ToList();
            TestAssert.True(numbers.Count > 2, $"True Grit is told ({string.Join(", ", match.Hero.Buffs.Select(buff => $"{buff.Name} {buff.Type} {buff.Stacks} slot {buff.Slot}"))}; {match.Log.Hits.Count} hits)");
            TestAssert.True(numbers.SkipWhile(number => number == 0).Take(3).SequenceEqual([1, 2, 3]) && numbers.Max() == 10, $"True Grit counts {string.Join(",", numbers)}");
        }
        using (var match = Arena("Udyr", "Garen", 2000))
        {
            var wire = Observe(match, Team.Order, match.Hero);
            match.Cast(3);
            match.Advance(0.5);
            TestAssert.Equal(3, Numbers(wire, "UdyrPhoenixStance").LastOrDefault(-1), "Phoenix Stance starts at 3");
        }
    }

    // 3.12 tooltip: "[client text]" In the replays of 3.11 to 3.13
    // the count is at 3 after every cast, also when he is in the stance already (14 of 14 that were at 1 or 2), whatever he hit before.
    [Check("scripting.fixes-312-the-first-attack-of-every-phoenix-stance-breathes-fire")]
    public static void PhoenixStance()
    {
        // Which of the four attacks after the cast breathe: the breath's magic damage (40 at rank 1, 200 at rank 5) comes with the hit.
        static string Swings(int skin, int rank, int before, int attacks)
        {
            using var match = new Match("Udyr", foeChampion: "Garen", skin: skin);
            for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = rank;
            match.Foe.Position = new Position2(7120, 7000);
            match.Foe.MaxHealth = match.Foe.Health = 100000;

            int Attacks(int from) => HitsOn(match, "Foe").Skip(from).Count(hit => hit.Kind == "Basic");
            void Attack(int count)
            {
                var from = HitsOn(match, "Foe").Count;
                match.Hero.AttackTarget = match.Foe.NetId;
                for (var step = 0; step < 900 && Attacks(from) < count; step++) match.Advance(Step);
                match.Hero.AttackTarget = 0;
                match.Advance(0.2);
            }

            if (before >= 0)
            {
                TestAssert.True(match.Cast(before), $"stance {before}");
                match.Advance(0.1);
                if (attacks > 0) Attack(attacks);
            }
            match.Refill();
            var start = HitsOn(match, "Foe").Count;
            TestAssert.True(match.Cast(3), "Phoenix Stance casts");
            match.Advance(0.1);
            Attack(4);
            var hits = HitsOn(match, "Foe").Skip(start).ToList();
            var breath = rank == 1 ? 40.0 : 200.0;
            return string.Concat(hits.Where(hit => hit.Kind == "Basic")
                .Select(swing => hits.Any(hit => hit.Kind == "SpellAoe" && Math.Abs(hit.At - swing.At) < Step / 2 && Math.Abs(hit.Raw - breath) < 0.01) ? 'F' : '-'));
        }
        TestAssert.Equal("F--F", Swings(0, 1, -1, 0), "his first stance");
        foreach (var before in new[] { 0, 1, 2 }) TestAssert.Equal("F--F", Swings(0, 1, before, 2), $"after two attacks in stance {before}");
        for (var attacks = 0; attacks < 4; attacks++) TestAssert.Equal("F--F", Swings(0, 1, 3, attacks), $"cast again after {attacks} attacks in the stance");
        TestAssert.Equal("F--F", Swings(3, 5, 3, 1), "Spirit Guard, rank 5, cast again after one attack");
    }

    // The same replays: a stance cast again is replaced (all 115 of the four stances whose cast is seen), so its layer is pushed anew and a swing under way is cancelled (6 of 6).
    [Check("scripting.fixes-312-a-stance-cast-again-starts-anew")]
    public static void StanceAgain()
    {
        for (var slot = 0; slot < 4; slot++)
        {
            using var match = Arena("Udyr", "Garen", 120);
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            TestAssert.True(match.Cast(slot), $"stance {slot}");
            match.Advance(1);
            var name = new[] { "UdyrTigerStance", "UdyrTurtleStance", "UdyrBearStance", "UdyrPhoenixStance" }[slot];
            var layer = Buff(match.Hero, name);
            var wire = Observe(match, Team.Order, match.Hero);
            match.Refill();
            match.Advance(0.5);
            wire.Packets.Clear();
            TestAssert.True(match.Cast(slot), $"stance {slot} again");
            match.Advance(0.1);
            TestAssert.True(layer is not null && Buff(match.Hero, name) is not null, $"{name} holds");
            TestAssert.Equal(1, wire.Packets.Count(entry => entry.Packet.Plaintext.Span[0] == 0xA0), $"{name}: the layer is pushed once more");
            TestAssert.Equal(1, match.Hero.Buffs.Count(buff => buff.Name.EndsWith("Stance", StringComparison.Ordinal)), $"{name}: one stance");
        }
    }

    // Riot's 3.11 and 3.12 servers remove these with the buff that made them; the first three never end by themselves.
    [Check("scripting.fixes-312-the-effect-of-a-buff-goes-with-the-buff")]
    public static void EffectsOfBuffs()
    {
        static (int Made, int Left) Count(Match match, string effect)
        {
            var ids = match.Log.EffectCalls.Where(call => string.Equals(call.Name, effect, StringComparison.OrdinalIgnoreCase)).Select(call => call.Id).ToList();
            return (ids.Count, ids.Count(id => !match.Log.Killed.Contains(id)));
        }

        using (var match = Arena("Trundle", "Garen", 200))
        {
            for (var cast = 0; cast < 2; cast++)
            {
                match.Refill();
                TestAssert.True(match.Cast(1, at: match.Hero.Position), "the ground is laid");
                match.Advance(3);
                var (made, left) = Count(match, "trundle_w_speed_buff.troy");
                TestAssert.True(made > 4 && left <= 2, $"the speed effect does not pile up: {made} made, {left} left");
                match.Advance(8);
                TestAssert.Equal(0, Count(match, "trundle_w_speed_buff.troy").Left, "none is left after the ground");
            }
            match.Refill();
            TestAssert.True(match.Cast(1, at: match.Hero.Position), "the ground is laid again");
            match.Advance(1);
            match.Hero.Position = new Position2(3000, 3000);
            match.Advance(1);
            TestAssert.Equal(0, Count(match, "trundle_w_speed_buff.troy").Left, "none is left off the ground");
        }
        using (var match = Arena("Trundle", "Garen", 120))
        {
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            TestAssert.True(match.Cast(0), "Chomp casts");
            match.Hero.AttackTarget = match.Foe.NetId;
            match.Advance(10);
            TestAssert.Equal((1, 0), Count(match, "trundle_q_buff_end.troy"), "the end of Chomp");
        }
        using (var match = Arena("Jayce", "Garen", 2000))
        {
            TestAssert.True(match.Cast(3), "he takes his cannon");
            match.Advance(1);
            TestAssert.True(match.Cast(2, at: match.Hero.Position), "the gate is placed under him");
            match.Advance(8);
            var (made, left) = Count(match, "jayce_wall_accel_buf.troy");
            TestAssert.True(made > 0 && left == 0, $"the haste of the gate: {made} made, {left} left");
        }
        using (var match = Arena("Zyra", "Garen", 600))
        {
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            match.Hero.HeroAutoAcquire = false;
            TestAssert.True(match.Cast(1, at: new Position2(7300, 7030)), "a seed is planted");
            match.Advance(0.5);
            TestAssert.True(match.Cast(2, at: match.Foe.Position), "Grasping Roots casts");
            var most = 0;
            for (var time = 0.0; time < 14; time += 0.25)
            {
                match.Advance(0.25);
                most = Math.Max(most, Count(match, "zyra_plant_overhead_indicator.troy").Left);
            }
            var (made, left) = Count(match, "zyra_plant_overhead_indicator.troy");
            TestAssert.True(made > 1 && most == 1 && left == 0, $"the aim of the plant: {made} made, {most} at once, {left} left");
        }
        using (var match = Arena("Karma", "Garen", 300))
        {
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            match.Hero.Health = 100;
            TestAssert.True(match.Cast(3), "Mantra casts");
            match.Advance(0.3);
            TestAssert.True(match.Cast(1, match.Foe), "Renewal casts");
            match.Advance(4);
            TestAssert.Equal((1, 0), Count(match, "karma_W_heal_01.troy"), "the heal of Renewal");
            TestAssert.Equal((1, 0), Count(match, "karma_W_heal_02.troy"), "the second heal of Renewal");
        }
        using (var match = Arena("Vi", "Garen", 120))
        {
            match.Foe.MaxHealth = match.Foe.Health = 100000;
            match.Hero.AttackTarget = match.Foe.NetId;
            match.Advance(5);
            match.Hero.AttackTarget = 0;
            match.Foe.Position = new Position2(12000, 12000);
            match.Advance(6);
            var (made, left) = Count(match, "VI_E_AttackSpeed_Knuckles.troy");
            TestAssert.True(made > 0 && left == 0, $"the knuckles: {made} made, {left} left");
        }
    }

    // 3.12 replay (aaa5b1e0, skin 5): the clip, then an AniviaEgg that dies at once. The two replays of the base skin have neither.
    [Check("scripting.fixes-312-blackfrost-anivia-breaks-her-shell")]
    public static void BlackfrostShell()
    {
        foreach (var skin in new[] { 0, 5 })
        {
            using var match = Arena("Anivia", "Garen", 2000);
            match.Hero.SkinId = skin;
            var wire = Observe(match, Team.Order, match.Hero);
            match.Advance(0.2);
            match.Runtime.SpellCombat.ApplyDamage(match.Foe, match.Hero, 100000, DamageType.True, DamageSourceKind.Spell);
            match.Advance(5.5);
            TestAssert.True(Holds(match.Hero, "Rebirth"), $"skin {skin}: she is an egg");
            wire.Packets.Clear();
            match.Advance(1.5);
            TestAssert.True(match.Hero.Alive && !Holds(match.Hero, "Rebirth"), $"skin {skin}: she hatched");
            var sent = wire.Packets.Select(entry => (entry.At, Bytes: entry.Packet.Plaintext.ToArray())).ToList();
            var clips = sent.Count(entry => entry.Bytes[0] == 0xB9 && BitConverter.ToUInt32(entry.Bytes, 1) == match.Hero.NetId &&
                System.Text.Encoding.ASCII.GetString(entry.Bytes, 13, entry.Bytes.Length - 14) == "Revive");
            TestAssert.Equal(skin == 5 ? 1 : 0, clips, $"skin {skin}: the clip");
            var shell = sent.FirstOrDefault(entry => entry.Bytes[0] == 0x81 && System.Text.Encoding.ASCII.GetString(entry.Bytes).Contains("AniviaEgg"));
            TestAssert.Equal(skin == 5, shell.Bytes is not null, $"skin {skin}: the shell");
            if (shell.Bytes is not null)
            {
                TestAssert.Equal(5u, BitConverter.ToUInt32(shell.Bytes, 22), "the shell wears her skin");
                var died = sent.FirstOrDefault(entry => entry.Bytes[0] == 0x69 && BitConverter.ToUInt32(entry.Bytes, 1) == BitConverter.ToUInt32(shell.Bytes, 5));
                TestAssert.True(died.Bytes is not null && died.At - shell.At < 0.05, "the shell breaks at once");
            }
            TestAssert.False(match.Runtime.World.Entities.Values.Any(unit => unit.ChampionName == "AniviaEgg" && unit.Alive), $"skin {skin}: no shell is left alive");
        }
    }

    // Riot's servers: Lulu's shield and Whimsy (3.11 and 3.12), Chomp cast again under its bonus (3.11, 68 of 71), Spirit Guard Udyr's kills by stance (3.11).
    [Check("scripting.fixes-312-effects-riot-sends-and-we-did-not")]
    public static void EffectsNeverSent()
    {
        static (int Made, int Left) Count(Match match, string effect)
        {
            var ids = match.Log.EffectCalls.Where(call => string.Equals(call.Name, effect, StringComparison.OrdinalIgnoreCase)).Select(call => call.Id).ToList();
            return (ids.Count, ids.Count(id => !match.Log.Killed.Contains(id)));
        }

        using (var match = Arena("Lulu", "Garen", 2000))
        {
            TestAssert.True(match.Cast(1, match.Hero), "Whimsy on herself");
            match.Advance(1);
            TestAssert.Equal((1, 1), Count(match, "lulu_w_buf_01.troy"), "the dust runs with her");
            TestAssert.Equal((1, 1), Count(match, "lulu_w_buf_02.troy"), "and the glitter");
            TestAssert.True(match.Cast(2, match.Hero), "Help, Pix! on herself");
            match.Advance(1);
            TestAssert.Equal((1, 1), Count(match, "lulu_e_shield_01.troy"), "the shield shows");
            match.Advance(9);
            foreach (var effect in new[] { "lulu_w_buf_01.troy", "lulu_w_buf_02.troy", "lulu_e_shield_01.troy" })
                TestAssert.Equal((1, 0), Count(match, effect), $"{effect} goes with its buff");
        }
        using (var match = Arena("Trundle", "Garen", 120))
        {
            void Chomp(int amped, string what)
            {
                match.Refill();
                match.Foe.MaxHealth = match.Foe.Health = 100000;
                TestAssert.True(match.Cast(0), $"Chomp casts {what}");
                match.Advance(0.1);
                TestAssert.Equal(amped, Count(match, "temp_trundle_q_ampedq.troy").Made, what);
                match.Hero.AttackTarget = match.Foe.NetId;
                match.Advance(2.5);
                match.Hero.AttackTarget = 0;
                TestAssert.Equal(0, Count(match, "temp_trundle_q_ampedq.troy").Left, $"none is left after the bite {what}");
            }
            Chomp(0, "without the bonus");
            TestAssert.True(Holds(match.Hero, "TrundleQ"), "he has the bonus");
            Chomp(1, "under the bonus");
            match.Advance(9);
            Chomp(1, "after the bonus");
        }
        foreach (var skin in new[] { 0, 3 })
        {
            using var match = Arena("Udyr", "Garen", 2000);
            match.Hero.SkinId = skin;
            foreach (var (slot, stance) in new[] { (0, "tiger"), (1, "turtle"), (2, "bear"), (3, "phoenix") })
            {
                match.Refill();
                TestAssert.True(match.Cast(slot), $"{stance} stance");
                match.Advance(0.5);
                foreach (var (team, name, effect) in new[] { (Team.Chaos, "Red_Minion_Basic", $"udyr_spirit_minion_death_{stance}.troy"), (Team.Neutral, "YoungLizard", $"udyr_spirit_creep_death_{stance}_small.troy") })
                {
                    var prey = match.Runtime.World.Register(new Entity(match.Runtime.World.Allocate(UnitType.Minion), EntityKind.Minion, UnitType.Minion, team, new Position2(7100, 7000)) { Name = name, MaxHealth = 300, Health = 300 });
                    match.Advance(0.1);
                    match.Runtime.SpellCombat.ApplyDamage(match.Hero, prey, 100000, DamageType.True, DamageSourceKind.Spell);
                    match.Advance(0.1);
                    TestAssert.Equal(skin == 3 ? 1 : 0, Count(match, effect).Made, $"skin {skin}: {effect}");
                }
            }
        }
    }

    private static string Text(List<(double At, string Name, double Seconds)> clips) => string.Join(", ", clips.Select(clip => $"{clip.At:0.00} {clip.Name} {clip.Seconds:0.##}"));

    private static List<(double At, string Name, double Seconds)> Played(string champion, Action<Match> play)
    {
        using var match = Arena(champion, "Ezreal", 200);
        match.Foe.MaxHealth = match.Foe.Health = 100000;
        var wire = Observe(match, Team.Order, match.Hero);
        play(match);
        return wire.Packets.Select(entry => (entry.At, Bytes: entry.Packet.Plaintext.ToArray()))
            .Where(entry => entry.Bytes.Length > 13 && entry.Bytes[0] == 0xB9 && BitConverter.ToUInt32(entry.Bytes, 1) == match.Hero.NetId)
            .Select(entry => (entry.At, System.Text.Encoding.ASCII.GetString(entry.Bytes, 13, entry.Bytes.Length - 14), Math.Round(BitConverter.ToSingle(entry.Bytes, 9), 3)))
            .ToList();
    }
}

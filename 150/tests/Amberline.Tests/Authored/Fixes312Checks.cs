using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Simulation;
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
            TestAssert.True(reached is > 0.28 and < 0.42, $"480 units at 1600, got {reached:0.00} s");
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
}

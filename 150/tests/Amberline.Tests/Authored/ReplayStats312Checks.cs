using Amberline.Core;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>What a buff does to a hero's statistics in the 3.11 to 3.13 replays, read from the statistics Riot's server sent when the buff came.</summary>
public static class ReplayStats312Checks
{
    private static Match Ready(string champion)
    {
        var match = new Match(champion);
        match.Learn(1);
        match.Refill();
        return match;
    }

    private static void Range(string champion, int slot, double delta)
    {
        using var match = Ready(champion);
        var before = match.Hero.AttackRange;
        TestAssert.True(match.Cast(slot, match.Hero), champion + " casts");
        match.Advance(0.6);
        TestAssert.Near(before + delta, match.Hero.AttackRange, 1e-6, champion + "'s attack range");
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failed");
    }

    [Check("scripting.replay-stats-312-darius-w-adds-twenty-attack-range")]
    public static void Darius() => Range("Darius", 1, 20);

    [Check("scripting.replay-stats-312-sejuani-w-adds-fifty-attack-range")]
    public static void Sejuani() => Range("Sejuani", 1, 50);

    [Check("scripting.replay-stats-312-rammus-rolls-without-attack-range")]
    public static void Rammus() => Range("Rammus", 0, -125);

    [Check("scripting.replay-stats-312-vi-e-adds-fifty-attack-range")]
    public static void Vi() => Range("Vi", 2, 50);

    [Check("scripting.replay-stats-312-rengar-q-gives-its-attack-speed-at-the-press")]
    public static void Rengar()
    {
        using var match = Ready("Rengar");
        match.Hero.Mana = 0; // no Ferocity: the plain Savagery
        var before = match.Hero.AttackSpeedMod;
        TestAssert.True(match.Cast(0, match.Hero), "Savagery");
        match.Advance(0.6);
        TestAssert.Near(0.3, match.Hero.AttackSpeedMod - before, 0.03, "thirty percent at rank 1, before any hit");
    }

    [Check("scripting.replay-stats-312-elise-spider-form-adds-ten-speed")]
    public static void Elise()
    {
        using var match = Ready("Elise");
        var before = match.Hero.Speed;
        TestAssert.True(match.Cast(3, match.Hero), "Spider Form");
        match.Advance(0.6);
        TestAssert.Near(before + 10.0, match.Hero.Speed, 0.5, "ten more movement speed");
    }

    [Check("scripting.replay-stats-312-corki-valkyrie-adds-three-hundred-speed")]
    public static void Corki()
    {
        using var match = Ready("Corki");
        var before = match.Hero.Speed;
        var top = before;
        TestAssert.True(match.Cast(1, null, at: new Position2(match.Hero.Position.X + 600, match.Hero.Position.Z)), "Valkyrie");
        for (var i = 0; i < 40; i++) { match.Advance(0.05); top = Math.Max(top, match.Hero.Speed); }
        TestAssert.True(top > before + 150.0, $"three hundred before the caps ({before} to {top})");
        TestAssert.Near(before, match.Hero.Speed, 0.5, "and back");
    }

    [Check("scripting.replay-stats-312-shyvana-dragon-breath-takes-fifteen-percent-armor")]
    public static void Shyvana()
    {
        using var match = Ready("Shyvana");
        var before = match.Foe.Armor;
        TestAssert.True(match.Cast(2, null, at: match.Foe.Position), "Flame Breath");
        match.Advance(1.0);
        TestAssert.True(Buff(match.Foe, "ShyvanaFireballMissile") is not null, "it marks the target: " + Names(match.Foe));
        TestAssert.Near(before, match.Foe.Armor, 0.05, "in her own form it takes no armor");

        using var dragon = Ready("Shyvana");
        TestAssert.True(dragon.Cast(3, null, at: new Position2(dragon.Hero.Position.X - 300, dragon.Hero.Position.Z)), "Dragon's Descent");
        dragon.Advance(1.5);
        TestAssert.True(dragon.Cast(2, null, at: dragon.Foe.Position), "Flame Breath as a dragon");
        dragon.Advance(1.0);
        TestAssert.True(Buff(dragon.Foe, "ShyvanaFireballMissileMinion") is not null, "the dragon's mark: " + Names(dragon.Foe));
        TestAssert.Near(before * 0.85, dragon.Foe.Armor, 0.05, "fifteen percent less armor");
    }

    [Check("scripting.replay-stats-312-xerath-w-locks-three-quarters-of-a-second")]
    public static void Xerath()
    {
        using var match = Ready("Xerath");
        TestAssert.True(match.Cast(1, match.Hero), "Locus of Power");
        match.Advance(0.3);
        TestAssert.Near(0.45, match.Hero.SpellCooldowns[1], 0.05, "0.75 s from the press");
    }
}

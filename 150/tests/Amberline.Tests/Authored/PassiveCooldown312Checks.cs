using Amberline.Core;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// The timer of the passive icon (mPassiveCooldownEndTime, mPassiveCooldownTotalTime) on the eight other champions whose passive Riot's 3.12
/// server timed in the 3.12 replays: Anivia, Blitzcrank, LeBlanc, Malphite, Miss Fortune, Shen, Volibear and Zac (Vi: Vi312Checks).
/// </summary>
public static class PassiveCooldown312Checks
{
    private static void Hit(Match match, double amount)
    {
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7150, 7000);
        TestAssert.True(match.Runtime.Combat.ApplyHit(match.Foe.NetId, match.Hero.NetId, amount, DamageType.True, DamageSourceKind.Basic, typeByte: 0x84),
            "the hit lands");
    }

    private static void Wait(Match match, double seconds)
    {
        for (var time = 0.0; time < seconds; time += 0.25) match.Advance(0.25);
    }

    private static void AssertTimer(Match match, double total, double from, string label)
    {
        TestAssert.Equal(total, match.Hero.PassiveCooldownTotalTime, label + ": the length");
        var end = match.Hero.PassiveCooldownEndTime - from;
        TestAssert.True(Math.Abs(end - total) < 0.3, $"{label}: ready {total} s later, got {end:0.00}");
    }

    private static Match Low(string champion, double fraction)
    {
        var match = new Match(champion, foeChampion: "Garen");
        match.Refill();
        match.Hero.Health = match.Hero.MaxHealth;
        match.Advance(0.25);
        TestAssert.Equal(0.0, match.Hero.PassiveCooldownTotalTime, "no timer before the passive is used");
        TestAssert.Equal(0.0, match.Hero.PassiveCooldownEndTime, "no end before the passive is used");
        Hit(match, match.Hero.MaxHealth * (1.0 - fraction));
        return match;
    }

    // 5 of 5 in 2 games: 90 s with ManaBarrierCooldown, then cleared (end at that moment, length 0).
    [Check("scripting.312-passive-timer-blitzcrank-mana-barrier")]
    public static void Blitzcrank()
    {
        using var match = Low("Blitzcrank", 0.25);
        TestAssert.Equal(0.0, match.Hero.PassiveCooldownTotalTime, "no timer above 20% health");
        Hit(match, match.Hero.MaxHealth * 0.1);
        var at = match.Now;
        TestAssert.True(Buff(match.Hero, "ManaBarrierCooldown") is not null, "Mana Barrier went off");
        AssertTimer(match, 90.0, at, "Mana Barrier");
        Wait(match, 91.0);
        TestAssert.True(Buff(match.Hero, "ManaBarrierCooldown") is null, "the wait is over");
        TestAssert.Equal(0.0, match.Hero.PassiveCooldownTotalTime, "cleared: the length");
        TestAssert.True(Math.Abs(match.Hero.PassiveCooldownEndTime - (at + 90.0)) < 0.5, "cleared: the end is when the wait ran out");
    }

    // 15 of 15 in 2 games: 120 s with VolibearPassiveCD, never cleared.
    [Check("scripting.312-passive-timer-volibear-chosen-of-the-storm")]
    public static void Volibear()
    {
        using var match = Low("Volibear", 0.2);
        var at = match.Now;
        TestAssert.True(Buff(match.Hero, "VolibearPassiveHeal") is not null, "Chosen of the Storm");
        AssertTimer(match, 120.0, at, "Chosen of the Storm");
    }

    // 18 times in 2 games: the end 60 s later.
    [Check("scripting.312-passive-timer-leblanc-mirror-image")]
    public static void LeBlanc()
    {
        using var match = Low("Leblanc", 0.3);
        AssertTimer(match, 60.0, match.Now, "Mirror Image");
    }

    // 889 times in 2 games: the end 10 s after each hit, the length 10.
    [Check("scripting.312-passive-timer-malphite-granite-shield")]
    public static void Malphite()
    {
        using var match = Low("Malphite", 0.9);
        AssertTimer(match, 10.0, match.Now, "the first hit");
        Wait(match, 3.0);
        Hit(match, 10.0);
        AssertTimer(match, 10.0, match.Now, "a hit 3 s later");
    }

    // 769 times in 2 games: the end 5 s after each hit from an enemy.
    [Check("scripting.312-passive-timer-miss-fortune-strut")]
    public static void MissFortune()
    {
        using var match = Low("MissFortune", 0.9);
        AssertTimer(match, 5.0, match.Now, "the first hit");
        Wait(match, 2.0);
        Hit(match, 10.0);
        AssertTimer(match, 5.0, match.Now, "a hit 2 s later");
    }

    // 4 of 4 in 2 games: 240 s with RebirthCooldown, as she hatches.
    [Check("scripting.312-passive-timer-anivia-rebirth")]
    public static void Anivia()
    {
        using var match = Low("Anivia", 0.01);
        Hit(match, match.Hero.MaxHealth);
        TestAssert.True(Buff(match.Hero, "Rebirth") is not null, "the egg");
        TestAssert.Equal(0.0, match.Hero.PassiveCooldownTotalTime, "no timer while in the egg");
        for (var time = 0.0; time < 10.0 && Buff(match.Hero, "Rebirth") is not null; time += 0.25) match.Advance(0.25);
        TestAssert.True(Buff(match.Hero, "Rebirth") is null && match.Hero.Alive, "she hatched");
        AssertTimer(match, 240.0, match.Now, "Rebirth");
    }

    // 12 of 12 in 2 games: 300 s as Cell Division starts; cleared when ZacRebirthCooldown runs out (10 of 10).
    [Check("scripting.312-passive-timer-zac-cell-division")]
    public static void Zac()
    {
        using var match = Low("Zac", 0.01);
        Hit(match, match.Hero.MaxHealth);
        var at = match.Now;
        TestAssert.True(Buff(match.Hero, "ZacRebirthCooldown") is not null, "Cell Division");
        AssertTimer(match, 300.0, at, "Cell Division");
        Wait(match, 301.0);
        TestAssert.True(Buff(match.Hero, "ZacRebirthCooldown") is null, "the wait is over");
        TestAssert.Equal(0.0, match.Hero.PassiveCooldownTotalTime, "cleared: the length");
    }

    // 1 game: 9 s from each Ki Strike; each later attack moves the end 1 s earlier and keeps the length (the end of the first wait is checked).
    [Check("scripting.312-passive-timer-shen-ki-strike")]
    public static void Shen()
    {
        using var match = new Match("Shen", foeChampion: "Garen");
        match.Hero.Position = new Position2(7000, 7000);
        var minion = LaneMinion(match, new Position2(7120, 7000));
        minion.MaxHealth = minion.Health = 100000;
        match.Hero.AttackTarget = minion.NetId;
        double? first = null;
        var moved = new List<double>();
        for (var time = 0.0; time < 6.0; time += 0.05)
        {
            minion.Position = new Position2(7120, 7000);
            minion.Waypoints.Clear();
            var before = match.Hero.PassiveCooldownEndTime;
            match.Advance(0.05);
            var after = match.Hero.PassiveCooldownEndTime;
            if (after == before) continue;
            if (first is not null && after > before) break;     // the next Ki Strike
            if (first is null)
            {
                first = match.Now;
                AssertTimer(match, 9.0, match.Now, "Ki Strike");
            }
            else moved.Add(before - after);
        }
        match.Hero.AttackTarget = 0;
        TestAssert.True(first is not null, "Ki Strike struck");
        TestAssert.True(moved.Count >= 2, $"later attacks moved the end, {moved.Count} times");
        TestAssert.True(moved.All(step => Math.Abs(step - 1.0) < 0.06), "each attack takes 1 s off: " + string.Join(", ", moved.Select(R)));
        TestAssert.Equal(9.0, match.Hero.PassiveCooldownTotalTime, "the length stays 9");
    }
}

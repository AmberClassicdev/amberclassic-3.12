using Amberline.Core;
using Amberline.Simulation.Combat;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// 3.12: a champion that cannot attack walks on inside its range of the unit it was ordered to attack. Riot's 3.11 and 3.12 replays: Rammus,
/// given an attack order in Powerball, rolls into his target; Garen in Judgment stops 104 to 131 units inside his range.
/// </summary>
public static class UnableToAttackChase312Checks
{
    private static Match Start(string champion, double distance)
    {
        var match = new Match(champion);
        match.Runtime.Waves!.AutomaticSpawningEnabled = false;
        match.Hero.Position = new Position2(7400 - distance, 7400);
        match.Foe.Position = new Position2(7400, 7400);
        match.Ally.Position = new Position2(3000, 3000);
        match.Foe.MaxHealth = match.Foe.Health = 50000;
        match.Learn(1);
        match.Refill();
        match.Advance(0.1);
        return match;
    }

    private static double Distance(Match match) => Math.Sqrt(
        Math.Pow(match.Hero.Position.X - match.Foe.Position.X, 2) + Math.Pow(match.Hero.Position.Z - match.Foe.Position.Z, 2));

    private static bool Hits(Match match, double seconds)
    {
        for (var step = 0; step < seconds / Step; step++)
        {
            match.Advance(Step);
            if (Buff(match.Foe, "PowerBallSlow") is not null) return true;
        }
        return false;
    }

    [Check("spells-312.rammus-powerball-rolls-into-the-champion-he-is-ordered-to-attack")]
    public static void PowerballRollsIntoItsTarget()
    {
        foreach (var distance in new[] { 600.0, 230.0 })
        {
            using var match = Start("Rammus", distance);
            TestAssert.True(match.Cast(0, match.Hero), "Powerball");
            match.Advance(0.1);
            match.Runtime.Spells.HeroOrders!.StartAttack(match.Hero, match.Foe);
            TestAssert.True(Hits(match, 3.0), $"ordered at {distance:0}: Rammus hits, he is at {Distance(match):0}");
            match.Advance(0.5);
            TestAssert.True(Buff(match.Hero, "PowerBall") is null, "the hit ends the roll");
        }
        // The order given first, the spell on the way.
        using var before = Start("Rammus", 600.0);
        before.Runtime.Spells.HeroOrders!.StartAttack(before.Hero, before.Foe);
        before.Advance(0.15);
        TestAssert.True(before.Cast(0, before.Hero), "Powerball on the way");
        TestAssert.True(Hits(before, 3.0), $"ordered before the spell: Rammus hits, he is at {Distance(before):0}");
    }

    [Check("spells-312.a-champion-that-can-attack-still-stops-at-its-range")]
    public static void AnAttackerStillStopsAtItsRange()
    {
        using var match = Start("Rammus", 600.0);
        match.Runtime.Spells.HeroOrders!.StartAttack(match.Hero, match.Foe);
        match.Advance(3.0);
        var reach = CombatService.AttackReach(match.Hero, match.Foe);
        TestAssert.True(Distance(match) <= reach && Distance(match) > reach - CombatService.ChaseDepth150, $"he stands at {Distance(match):0} of {reach:0}");
    }

    [Check("spells-312.garen-judgment-closes-a-hundred-units-inside-his-range")]
    public static void JudgmentClosesInsideTheRange()
    {
        using var match = Start("Garen", 400.0);
        TestAssert.True(match.Cast(2, match.Hero), "Judgment");
        match.Advance(0.1);
        match.Runtime.Spells.HeroOrders!.StartAttack(match.Hero, match.Foe);
        match.Advance(2.0);
        var reach = CombatService.AttackReach(match.Hero, match.Foe);
        TestAssert.True(Distance(match) < reach - 80.0 && Distance(match) > reach - 145.0, $"he spins at {Distance(match):0} of {reach:0}");
    }
}

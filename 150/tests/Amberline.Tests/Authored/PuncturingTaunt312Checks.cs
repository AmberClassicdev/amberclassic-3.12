using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Puncturing Taunt can no longer target minions (V3.7): the 3.12 record carries the lane minion bit.</summary>
public static class PuncturingTaunt312Checks
{
    [Check("scripting.rammus-312-puncturing-taunt-takes-no-lane-minion")]
    public static void TauntTakesNoLaneMinion()
    {
        using var match = new Match("Rammus");
        match.Learn(1);
        match.Refill();
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7200, 7000);
        var minion = LaneMinion(match, new Position2(7000, 7200));
        match.Advance(0.1);
        TestAssert.False(match.CanCast(2, minion).Allowed, "a lane minion is refused");
        TestAssert.True(match.CanCast(2, match.Foe).Allowed, "a champion is accepted");
    }
}

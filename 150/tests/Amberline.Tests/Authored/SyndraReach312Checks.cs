using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Transcendent: Unleashed Power reaches 75 further at rank 3 (V1.0.0.154, and the tooltip of the passive).</summary>
public static class SyndraReach312Checks
{
    [Check("scripting.syndra-312-unleashed-power-reaches-75-further-at-rank-three")]
    public static void UnleashedPowerReach()
    {
        foreach (var (rank, accepted) in new[] { (2, false), (3, true) })
        {
            using var match = new Match("Syndra", foeChampion: "Annie");
            match.Learn(rank);
            match.Refill();
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(7740, 7000);
            match.Advance(0.1);
            TestAssert.Equal(accepted, match.CanCast(3, match.Foe).Allowed, $"at 740 units, rank {rank}");
        }
    }
}

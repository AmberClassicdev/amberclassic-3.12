using Amberline.Core;

namespace Amberline.Tests;

public static partial class ChampionLiveRegressionChecks
{
    /// <summary>
    /// Owner report, 18 December 2026 ("feels off"): a cone spell with no unit loop of its own hits the units found in
    /// the cone at the start of the cast, wherever they are when the windup ends (Cone.StillHit). Riot's 1.0.0.150/151 replays (22 December 2026):
    /// it hits the units in the cone when the windup ends too (7 of 13, the project owner's choice). So a unit
    /// inside at the press that leaves during the windup is hit, and so is one that walks in; one outside at both moments is not. The hero is
    /// moved by hand right after the press: the windup of these spells (0.25 s, Feral Scream 0.5 s) has not ended yet.
    /// </summary>
    [Check("spells-live-cone-hits-the-units-of-the-start-and-of-the-end")]
    public static void ConesHitTheUnitsOfTheStartAndOfTheEnd()
    {
        foreach (var (champion, slot, spell) in new[]
                 {
                     ("Annie", 1, "Incinerate"),
                     ("Chogath", 1, "FeralScream"), ("Mordekaiser", 2, "MordekaiserSyphonOfDestruction"),
                 })
        foreach (var (insideAtPress, insideAtEnd) in new[] { (true, false), (false, true), (false, false) })
        {
            using var match = new Match(champion, Team.Order, enemyChampion: "Vayne");
            var caster = match.Hero(0);
            var foe = match.Hero(1);
            var inside = caster.Position + new Position2(250, 0);
            var outside = caster.Position + new Position2(250, 900);
            foe.Position = insideAtPress ? inside : outside;
            // The first tick puts the hero's own maximum health back over the 5000 the match starts with.
            match.Runtime.Tick(0.05);
            var health = foe.Health;
            match.CastDirected(0, slot, caster.Position, caster.Position + new Position2(400, 0));
            foe.Position = insideAtEnd ? inside : outside;
            match.Runtime.Tick(1.0);
            var who = $"{champion} {spell}, foe {(insideAtPress ? "inside" : "outside")} at the press, {(insideAtEnd ? "inside" : "outside")} at the end";
            var hit = insideAtPress || insideAtEnd;
            TestAssert.True(hit ? foe.Health < health : foe.Health == health,
                $"{who}: {(hit ? "hit" : "not hit")} (health {health:0.#} -> {foe.Health:0.#})");
        }
    }
}

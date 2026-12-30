using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Elise's Rappel and her spiderlings after the V3.10 changes, with the times of two 3.12 replays.</summary>
public static class Elise312Checks
{
    private static List<Entity> Brood(Match match) =>
        match.Runtime.World.Entities.Values.Where(entity => entity.Alive && Buff(entity, "EliseSpiderlingStats") is not null).ToList();

    private static Match Spider()
    {
        var match = new Match("Elise", foeChampion: "Sivir");
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7400, 7000);
        match.Learn(5);
        match.Refill();
        Authored150EliseChecks.NoBrood(match);
        TestAssert.True(match.Cast(0, match.Foe), "Neurotoxin readies a spiderling");
        match.Advance(1.0);
        match.Refill();
        TestAssert.True(match.Cast(3), "Spider Form");
        match.Advance(1.0);
        match.Refill();
        return match;
    }

    [Check("scripting.replay-312-elise-starts-and-respawns-with-a-full-brood")]
    public static void FullBrood()
    {
        using var match = new Match("Elise", foeChampion: "Sivir");
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7400, 7000);
        int Ready() => match.Hero.Buffs.Where(buff => buff.Name == "EliseSpiderlingsReady").Select(buff => buff.Stacks).DefaultIfEmpty(0).Max();
        match.Advance(0.5);
        TestAssert.Equal(2, Ready(), "two spiderlings at the start of the game");
        match.Runtime.Combat.Kill(match.Hero, match.Foe.NetId);
        match.Runtime.Combat.ScheduleRespawn(match.Hero);
        match.Advance(0.5);
        TestAssert.False(match.Hero.Alive, "she dies");
        TestAssert.Equal(0, Ready(), "her brood dies with her");
        for (var i = 0; i < 80 && !match.Hero.Alive; i++) match.Advance(1.0);
        match.Advance(0.5);
        TestAssert.True(match.Hero.Alive, "she respawns");
        TestAssert.Equal(2, Ready(), "two spiderlings as she respawns");
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
    }

    [Check("scripting.elise-312-comes-down-before-her-spiderlings")]
    public static void Descent()
    {
        using var match = Spider();
        var pet = Brood(match).Single();
        TestAssert.True(match.Cast(2, match.Foe), "Rappel on the foe");
        for (var step = 0; step < 60 && (step < 3 || Buff(match.Hero, "EliseSpiderE") is not null); step++) match.Advance(Step);
        double her = -1, brood = -1;
        match.Hero.SpellCooldowns[0] = 0;
        TestAssert.False(match.Cast(0, match.Foe), "no Venomous Bite as she comes down");
        for (var step = 1; step <= 40; step++)
        {
            match.Advance(Step);
            if (her < 0 && match.Runtime.Combat.IsTargetable(match.Hero, match.Foe)) her = step * Step;
            if (brood < 0 && match.Runtime.Combat.IsTargetable(pet, match.Foe)) brood = step * Step;
        }
        TestAssert.True(her is >= 0.32 and <= 0.42, $"she is back in reach 0.35 s after she starts down ({her:0.00})");
        TestAssert.True(brood is >= 0.38 and <= 0.55, $"her spiderling 0.45 s ({brood:0.00})");
        TestAssert.True(match.Cast(0, match.Foe), "Venomous Bite once down");
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
    }

    [Check("scripting.elise-312-spiderlings-stop-with-human-form")]
    public static void HumanForm()
    {
        using var match = Spider();
        var pet = Brood(match).Single();
        TestAssert.True(match.Cast(3), "Human Form");
        match.Advance(2 * Step);
        TestAssert.False(match.Runtime.Combat.IsTargetable(pet, match.Foe), "the spiderling is out of reach at once");
        var (at, health) = (pet.Position, match.Foe.Health);
        match.Advance(0.9);
        TestAssert.True(Math.Abs(at.X - pet.Position.X) + Math.Abs(at.Z - pet.Position.Z) < 1 && match.Foe.Health >= health, "and does nothing more");
        match.Advance(0.6);
        TestAssert.Equal(0, Brood(match).Count, "then it is gone");
        TestAssert.Equal(0, match.Module.ScriptFailures.Count, "no script failure");
    }
}

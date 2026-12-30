using Amberline.Core;
using Amberline.Data;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// NOT RETAIL. The champion added beside the 116 (<see cref="AddedChampions"/>): Karma as she was before V3.5. Her files are no part of the 3.12 client,
/// so without them these checks say so and end. Expected numbers are those of Riot's 3.03 replay of 14 March 2013.
/// </summary>
public static class AddedChampionChecks
{
    private static bool Here(string check)
    {
        if (AddedChampions.Served(new GameDataPaths(GameDataPaths.ResolveRoot()), AddedChampions.OldKarma)) return true;
        Console.WriteLine($"{check}: not run, the game folder has no {AddedChampions.OldKarma}");
        return false;
    }

    private static Match Arena(bool abilityPower = false)
    {
        var match = new Match(AddedChampions.OldKarma, foeChampion: "Orianna");
        match.Learn(1);
        for (var slot = 0; slot < 4; slot++) match.Module.Router!.RunLevelUpSpell(match.Hero, slot);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7300, 7000);
        match.Foe.SpellBlock = match.Foe.Armor = 0.0;
        match.Foe.Health = match.Foe.MaxHealth = 5000.0;
        if (abilityPower) match.GiveAbilityPower();
        match.Advance(0.1);
        return match;
    }

    [Check("authored312.added-karma-casts-every-spell-with-and-without-mantra")]
    public static void Casts()
    {
        if (!Here("added-karma-casts")) return;
        foreach (var mantra in new[] { false, true })
            for (var slot = 0; slot < 3; slot++)
            {
                using var match = Arena();
                if (mantra)
                {
                    TestAssert.True(match.Cast(3, match.Hero), "Mantra is cast");
                    match.Advance(0.3);
                }
                var name = match.Module.SpellName(match.Hero, slot);
                TestAssert.True(match.Cast(slot, slot == 2 ? match.Hero : match.Foe), $"{name} is cast");
                match.Advance(8.0);
                TestAssert.Equal(0, match.Module.ScriptFailures.Count, $"{name}: {string.Join(" | ", match.Module.ScriptFailures.Select(f => f.Message))}");
            }
    }

    [Check("authored312.added-karma-heavenly-wave-has-the-old-ratio")]
    public static void HeavenlyWave()
    {
        if (!Here("added-karma-heavenly-wave")) return;
        (double Dealt, double Power) Wave(bool abilityPower)
        {
            using var match = Arena(abilityPower);
            var before = match.Foe.Health;
            TestAssert.True(match.Cast(0, match.Foe), "Heavenly Wave is cast");
            for (var step = 0; step < 20 && match.Foe.Health >= before; step++) match.Advance(0.05);
            return (before - match.Foe.Health, match.Hero.AbilityPower);
        }
        var (plain, none) = Wave(false);
        var (more, power) = Wave(true);
        TestAssert.True(plain > 0.0 && power > none, "it hits, and the ability power is there");
        TestAssert.Near(0.6 * (power - none), more - plain, 1.0, "0.6 of the ability power");
    }

    // With or without her files: the death recap reads the record of every champion it names, inside the first champion spell's damage.
    [Check("authored312.added-karma-absent-leaves-every-spell-its-damage")]
    public static void Absent()
    {
        var paths = new GameDataPaths(GameDataPaths.ResolveRoot());
        TestAssert.Equal(AddedChampions.Served(paths, AddedChampions.OldKarma),
            Amberline.Simulation.Combat.DeathRecapOrigin.ChampionNames.Contains(AddedChampions.OldKarma), "named only where she is installed");
        Amberline.Simulation.Combat.DeathRecapOrigin.Prepare();
    }
}

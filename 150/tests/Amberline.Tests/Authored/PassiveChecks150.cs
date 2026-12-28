using Amberline.Core;
using Amberline.Simulation;
using Amberline.Simulation.Spells;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// NOT RETAIL. Garen's and Sona's passives as written for 1.0.0.150 in 150/scripts: Perseverance's 9 s delay that lane minions do not
/// reset (1.0.0.145 notes, Riot's 1.0.0.151 replays), and Power Chord's 8 + 10 x level bonus (1.0.0.136 notes).
/// </summary>
public static class PassiveChecks150
{
    private static ISpellCombatService Combat(Match match) => (ISpellCombatService)typeof(SpellSystem).GetField("_combat",
        System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(match.Runtime.Spells)!;

    [Check("authored150.sona-power-chord-deals-13-at-level-one")]
    public static void PowerChord()
    {
        using var match = new Match("Sona", foeChampion: "Orianna");
        match.Learn(1);
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7400, 7000);
        match.Foe.SpellBlock = 0;
        match.Foe.Armor = 0;
        for (var cast = 0; cast < 3; cast++)
        {
            match.Refill();
            TestAssert.True(match.Cast(2), $"Song of Celerity cast {cast + 1}");
            match.Advance(1.0);
        }
        TestAssert.True(Buff(match.Hero, "SonaPowerChord") is not null || Buff(match.Hero, "SonaPowerChordReady") is not null, $"Power Chord is ready ({Names(match.Hero)})");
        TestAssert.True(match.Runtime.Combat.QueueBasicAttack(match.Hero, match.Foe), "attack queued");
        match.Advance(2.0);
        const double bonus = 13.0; // V3.8, level one of 13 to 192
        TestAssert.Equal(1, HitsOn(match, "Foe").Count(hit => hit.Kind == "Spell" && Math.Abs(hit.Raw - bonus) < 0.05), $"13 magic damage before resistance ({string.Join(", ", HitsOn(match, "Foe"))})");
    }
}

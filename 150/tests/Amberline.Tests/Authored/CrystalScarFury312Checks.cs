using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Patch notes V1.0.0.153: Crystal Scar's aura on energy and fury champions, and the fury of the health relics.</summary>
public static class CrystalScarFury312Checks
{
    [Check("authored312.crystal-scar-aura-gives-energy-and-fury")]
    public static void AuraGivesEnergyAndFury()
    {
        foreach (var (map, energy, tryndamere, renekton, shyvana) in new[] { (1, 10.0, 5.0, 5.0, 2.0), (8, 12.0, 6.65, 6.65, 2.5) })
        {
            foreach (var champion in new[] { "LeeSin", "Akali" })
            {
                using var match = Ready(champion, map);
                match.Hero.Mana = 20;
                match.Advance(2.0);
                // 3%: the server adds the resource by steps.
                TestAssert.Near(energy * 2.0, match.Hero.Mana - 20.0, energy * 0.06, $"map {map}: {champion}'s energy over two seconds");
            }
            foreach (var (champion, fury) in new[] { ("Tryndamere", tryndamere), ("Renekton", renekton), ("Shyvana", shyvana) })
            {
                using var match = Ready(champion, map);
                TestAssert.Near(fury, AttackFury(match), 0.01, $"map {map}: {champion}'s fury for an attack");
            }
        }
    }

    [Check("authored312.a-health-relic-gives-fury")]
    public static void HealthRelicGivesFury()
    {
        foreach (var (champion, fury) in new[] { ("Tryndamere", 10.0), ("Renekton", 20.0), ("Shyvana", 6.0) })
        {
            using var match = Ready(champion, 8);
            match.Hero.Mana = 30;
            ScriptBuff(match.Runtime, match.Hero, "OdinShieldRelicBuffHeal", 1.0);
            TestAssert.Near(fury, match.Hero.Mana - 30.0, 0.01, $"{champion}'s fury for a health relic");
        }
    }

    private static Match Ready(string champion, int map)
    {
        var match = new Match(champion, foeChampion: "Sivir", mapId: map);
        var hero = match.Hero;
        for (var level = 2; level <= 6; level++) { hero.Level = level; match.Module.Router!.OnLevelChanged(hero); }
        hero.SpellRanks[3] = 1;
        match.Module.OnRankUp(match.Runtime.Spells, hero, 3, 1);
        match.Foe.Position = new Position2(hero.Position.X + 150, hero.Position.Z);
        match.Advance(1.5);
        return match;
    }

    private static double AttackFury(Match match)
    {
        match.Foe.Health = match.Foe.MaxHealth;
        match.Hero.Mana = 0;
        match.Hero.AttackTarget = match.Foe.NetId;
        var before = match.Log.Hits.Count;
        for (var step = 0; step < 90; step++)
        {
            var mana = match.Hero.Mana;
            match.Advance(Step);
            if (match.Log.Hits.Skip(before).Any(line => line.Contains("->Foe ", StringComparison.Ordinal))) return match.Hero.Mana - mana;
        }
        throw new InvalidOperationException("no attack");
    }
}

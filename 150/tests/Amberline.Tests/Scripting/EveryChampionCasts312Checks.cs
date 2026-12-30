using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation.Spells;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Every champion casts each of his four spells twice at an enemy and attacks: no script of his may fail.</summary>
public static class EveryChampionCasts312Checks
{
    [Check("scripting.every-champion-casts-and-attacks-without-a-script-failure", TimeoutSeconds = 900)]
    public static void EveryChampionCasts()
    {
        var failures = new List<string>();
        var report = Environment.GetEnvironmentVariable("AMBERLINE_CAST_REPORT");
        foreach (var champion in ChampionCatalog.PlayableNames.Where(name => AddedChampions.Served(GameData.Default.Paths, name)).Order(StringComparer.Ordinal))
        {
            try
            {
                using var match = new Match(champion);
                match.Hero.Level = 16;
                match.Learn(3);
                for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = Math.Min(3, GameData.Default.SpellMaxLevel(champion, slot));
                match.Foe.Position = new Position2(7150, 7000);
                match.Foe.PermanentStatMods["FlatHPPoolMod"] = 100_000;
                for (var round = 0; round < 2; round++)
                    for (var slot = 0; slot < 4; slot++)
                    {
                        match.Refill();
                        match.Hero.Position = new Position2(7000, 7000);
                        match.Foe.Position = new Position2(7150, 7000);
                        match.Foe.Health = match.Foe.MaxHealth;
                        match.Hero.Health = match.Hero.MaxHealth;
                        var before = match.Log.Hits.Count;
                        var cast = match.Cast(slot, match.Foe) || match.Cast(slot, at: match.Foe.Position) || match.Cast(slot, match.Hero) || match.Cast(slot);
                        match.Advance(1.0);
                        if (match.Foe.Alive) match.Runtime.Combat.QueueBasicAttack(match.Hero, match.Foe);
                        match.Advance(2.0);
                        if (report is not null)
                            File.AppendAllText(report, $"{champion} {round} {slot} {match.Module.SpellName(match.Hero, slot)} cast={cast} foe={match.Foe.Health:0} {string.Join(" ; ", match.Log.Hits.Skip(before))}\n");
                    }
                foreach (var failure in match.Module.ScriptFailures.Concat(match.Runtime.Spells.UnitScripts!.ScriptFailures)
                             .Select(failure => $"{champion}: {failure.Script}.{failure.Hook} {failure.BlockPath}: {failure.Message}").Distinct())
                    failures.Add(failure);
            }
            catch (Exception exception)
            {
                failures.Add($"{champion}: {exception.GetType().Name}: {exception.Message}");
            }
        }
        TestAssert.Equal(0, failures.Count, string.Join(Environment.NewLine, failures));
    }
}

using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Data;
using Amberline.Network.Sessions;
using Amberline.Simulation.Combat;
using Amberline.Simulation.Maps;

namespace Amberline.Tests;

public static class Map10Altar312Checks
{
    /// <summary>
    /// The altars as twelve 3.10 Twisted Treeline replays and the V1.0.0.152 and V1.0.0.153 notes have them: two champions capture a fifth
    /// faster than one, a hit takes the champion off the altar for two seconds, both teams on it hold the meter still and mark the altar, a
    /// stealthed champion does not capture a neutral altar but does an enemy one, where it is shown to the holders, and a capture pays 80 to
    /// the whole team.
    /// </summary>
    [Check("map10.altar-rules-312", Serial = true, TimeoutSeconds = 300)] // Serial: the match reads the process's map.
    public static void AltarRules()
    {
        var map10 = GameDataPaths.Default.ForMap(GameMaps.TwistedTreeline2012);
        GameData.ConfigureDefault(map10);
        try
        {
            SessionParticipantDefinition[] roster =
            [
                new(1, 0, "A", "Annie", Team.Order), new(2, 1, "B", "Annie", Team.Order), new(3, 2, "C", "Annie", Team.Chaos),
            ];
            using var runtime = MatchRuntime.CreateProduction(NavigationGrid.Load(map10), GameData.Default,
                readySettleSeconds: 0.0, random: new SeededRandomSource(312), roster: roster, mapId: GameMaps.TwistedTreeline2012);
            runtime.World.Clock.SetVirtual(0.0);
            runtime.Session.CreateWorld();
            for (var id = 1; id <= 3; id++)
            {
                TestAssert.True(runtime.Session.Authenticate(id, runtime.Session.BuildKeyCheck((ulong)id)) is not null, "authenticate");
                runtime.Session.Spawn(id);
                runtime.Session.MarkReady(id);
            }
            runtime.Session.RunSchedulers();
            var script = (runtime.Dependencies.Simulation as ProductionSimulationDriver)?.MapScript?.Target as TwistedTreelineScript;
            TestAssert.True(script is not null, "map 10 runs TwistedTreelineScript");
            var west = script!.Altars[0];
            var heroes = runtime.Session.Participants.Select(participant => participant.Hero!).ToArray();
            var (first, second, enemy) = (heroes[0], heroes[1], heroes[2]);
            var home = heroes.ToDictionary(hero => hero, hero => hero.Position);
            var on = new HashSet<Entity>();
            foreach (var hero in heroes)
            {
                hero.HeroAutoAcquire = false;
                hero.MaxHealth = hero.Health = 50000;
            }
            const double step = 1.0 / 30.0;
            double Now() => runtime.Combat.CurrentTime;
            void Run(double seconds)
            {
                for (var end = Now() + seconds - 1e-6; Now() < end;)
                {
                    foreach (var hero in heroes) hero.Position = on.Contains(hero) ? TwistedTreelineScript.WestAltar : home[hero];
                    runtime.Tick(step);
                }
            }
            bool Has(Entity unit, string buff) => unit.Buffs.Any(state => state.Name == buff);

            Run(TwistedTreelineScript.AltarUnlockSeconds + 1.0 - Now());

            // A stealthed champion on a neutral altar.
            on.Add(first);
            first.StealthHidden = true;
            Run(1.0);
            TestAssert.Near(0.0, west.Progress, 1e-9, "a stealthed champion does not capture a neutral altar");
            TestAssert.False(Has(first, "TreelineLanternReveal"), "nor does the altar reveal it");
            first.StealthHidden = false;

            // One, then two champions.
            Run(1.0);
            TestAssert.Near(1.0 / 8.789, west.Progress, 0.006, "one champion alone: 600 of 20000 every 0.2585 s");
            on.Add(second);
            var before = west.Progress;
            Run(1.0);
            TestAssert.Near(1.2 / 8.789, west.Progress - before, 0.006, "two champions: 720");

            // The hit champion is off the altar for two seconds, the other goes on alone.
            on.Remove(second);
            Run(0.1);
            before = west.Progress;
            runtime.SpellCombat.ApplyDamage(enemy, first, 10, DamageType.True, DamageSourceKind.Spell);
            Run(1.9);
            TestAssert.True(Has(first, "TreelineLanternCapDamage") && !Has(first, "TreelineLanternCap"), "a hit ends the capture and marks the champion");
            TestAssert.Near(before - 0.5 * 1.9 / 8.789, west.Progress, 0.012, "the meter goes back at half speed meanwhile");
            Run(0.4);
            TestAssert.True(Has(first, "TreelineLanternCap") && !Has(first, "TreelineLanternCapDamage"), "two seconds later it captures again");

            // Both teams.
            on.Add(enemy);
            Run(0.1);
            before = west.Progress;
            Run(2.0);
            TestAssert.Near(before, west.Progress, 1e-9, "both teams on it: the meter holds");
            TestAssert.True(Has(west.Unit!, "TreelineLanternCapInterrupt"), "the altar shows TreelineLanternCapInterrupt");
            TestAssert.False(Has(first, "TreelineLanternCap"), "nobody captures");
            on.Remove(enemy);
            Run(1.3);
            TestAssert.False(Has(west.Unit!, "TreelineLanternCapInterrupt"), "it ends a second after the last contest");

            // The capture pays the whole team, the one far away too.
            var gold = heroes.Select(hero => hero.Gold).ToArray();
            while (west.Owner == Team.Neutral && Now() < 220.0) Run(step);
            TestAssert.Equal(Team.Order, west.Owner, "Order takes the altar");
            TestAssert.True(first.Gold - gold[0] >= 80.0 && second.Gold - gold[1] >= 80.0, "80 gold to each of Order's champions");
            TestAssert.True(enemy.Gold - gold[2] < 40.0, "none to the enemy");

            // An enemy altar shows who stands on it, locked or not, and a stealthed champion captures it.
            on.Clear();
            on.Add(enemy);
            enemy.StealthHidden = true;
            Run(0.5);
            TestAssert.True(Has(enemy, "TreelineLanternReveal"), "a champion on an enemy altar is revealed");
            var bubbles = runtime.World.TimedVisionBubbles.Where(bubble => bubble.Team == Team.Order && bubble.AnchorNetId == enemy.NetId).ToList();
            TestAssert.True(bubbles.Any(bubble => bubble.Radius == 400.0 && !bubble.RevealStealth) &&
                            bubbles.Any(bubble => bubble.Radius == 50.0 && bubble.RevealStealth), "by two bubbles of the holders that follow it");
            on.Clear();
            Run(0.8);
            TestAssert.False(Has(enemy, "TreelineLanternReveal"), "half a second after it left it is not");
            TestAssert.False(runtime.World.TimedVisionBubbles.Any(bubble => bubble.AnchorNetId == enemy.NetId && bubble.Radius is 400.0 or 50.0), "nor its bubbles");
            Run(west.LockedUntil + 0.2 - Now());
            on.Add(enemy);
            Run(2.0);
            TestAssert.True(west.Capturing == Team.Chaos && west.Progress > 0.2, "a stealthed champion captures an enemy altar, which reveals it");
        }
        finally
        {
            GameData.ConfigureDefault(GameDataPaths.Default);
        }
    }
}

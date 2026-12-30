using Amberline.Core;
using Amberline.Network.Protocol;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Trundle's Chomp is his attack: the bite lands at the end of an attack windup, and he attacks on (a 3.11 replay, 69 bites; patch notes V3.6).</summary>
public static class Chomp312Checks
{
    private static Match Arena(string champion, int rank = 1, double gap = 150)
    {
        var match = new Match(champion, foeChampion: "Garen");
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7000 + gap, 7000);
        match.Foe.MaxHealth = match.Foe.Health = 100000;
        match.Hero.Level = 9;
        for (var slot = 0; slot < 3; slot++) match.Hero.SpellRanks[slot] = rank;
        match.Runtime.HeroStats.Refresh(match.Hero, push: false);
        match.Refill();
        match.Advance(0.3);
        return match;
    }

    private static bool Holds(Entity unit, string name) => unit.Buffs.Any(buff => string.Equals(buff.Name, name, StringComparison.OrdinalIgnoreCase));

    [Check("scripting.chomp-312-lands-at-the-end-of-the-windup-and-he-attacks-on")]
    public static void Windup()
    {
        foreach (var bows in new[] { 0, 3 })
        {
            using var match = Arena("Trundle");
            match.Hero.Inventory = Enumerable.Range(0, 6).Select(slot => slot < bows ? new InventorySlot(1043, 1) : null).ToArray();
            match.Runtime.HeroStats.Refresh(match.Hero, push: false);
            TestAssert.True(match.Cast(0), "Chomp casts");
            match.Hero.AttackTarget = match.Foe.NetId;
            var start = double.NaN;
            for (var step = 0; step < 20 && HitsOn(match, "Foe").Count == 0; step++)
            {
                match.Advance(Step);
                if (double.IsNaN(start) && Holds(match.Foe, "TrundleQSlow")) start = match.Now;
            }
            TestAssert.False(double.IsNaN(start), "the slow starts with the swing");
            TestAssert.Equal(1, HitsOn(match, "Foe").Count, "the bite lands once");
            var windup = match.Now - start;
            TestAssert.True(windup >= match.Hero.AttackWindup - Step - 1e-6 && windup <= match.Hero.AttackWindup + 2 * Step,
                $"after the windup of an attack: {windup:0.000} s for {match.Hero.AttackWindup:0.000} s");
            TestAssert.False(Holds(match.Hero, "TrundleTrollSmash"), "it is spent as it lands");
            TestAssert.True(Holds(match.Hero, "TrundleQ") && Holds(match.Foe, "TrundleQDebuff"), "and saps the target");
            match.Advance(match.Hero.AttackPeriod * 2 + 0.2);
            TestAssert.Equal(3, HitsOn(match, "Foe").Count, "two attacks follow without a new order");
        }
    }

    [Check("scripting.chomp-312-deals-the-numbers-of-each-rank")]
    public static void Ranks()
    {
        for (var rank = 1; rank <= 5; rank++)
        {
            using var match = Arena("Trundle", rank);
            var damage = match.Hero.AttackDamage * (0.95 + 0.05 * rank) + 20 * rank;
            TestAssert.True(match.Cast(0), "Chomp casts");
            match.Hero.AttackTarget = match.Foe.NetId;
            match.Advance(0.6);
            var hits = HitsOn(match, "Foe");
            TestAssert.Equal(1, hits.Count, $"rank {rank}: one hit");
            TestAssert.Near(damage, hits[0].Raw, 0.6, $"rank {rank}");
        }
    }

    // The two attack spells the client's data calls uncancellable and instant at once: a click in the windup waits for the blow.
    [Check("scripting.chomp-312-a-click-in-the-windup-does-not-take-the-blow-away")]
    public static void Click()
    {
        foreach (var champion in new[] { "Trundle", "Nasus" })
        {
            using var match = Arena(champion);
            _ = Observe(match, Team.Order, match.Hero);
            match.Advance(0.3);
            TestAssert.True(match.Cast(0), $"{champion}: Q casts");
            match.Hero.AttackTarget = match.Foe.NetId;
            for (var step = 0; step < 20 && !match.Runtime.Combat.IsWindingUpOn(match.Hero, match.Foe); step++) match.Advance(Step);
            match.Advance(Step);
            TestAssert.Equal(0, HitsOn(match, "Foe").Count, $"{champion}: still winding up");
            var packet = ClientGameplayPackets.MoveOrder(match.Hero.NetId, 2, new Position2(5000, 7000), 0);
            TestAssert.True(match.Runtime.Session.DispatchGameplay(1, 1, packet.Plaintext.Span, match.Runtime.Dependencies.Gameplay), "the click");
            match.Advance(1);
            TestAssert.Equal(1, HitsOn(match, "Foe").Select(hit => hit.At).Distinct().Count(), $"{champion}: the blow lands ({string.Join(" / ", match.Log.Hits)})");
            TestAssert.True(match.Hero.Position.X < 6990, $"{champion}: and he walks after it");
        }
    }
}

using Amberline.Core;
using Amberline.Core.Buffs;
using Amberline.Simulation.Spells;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Summoner spells of a champion under a control effect in 3.12. SummonerFlash.inibin has CanCastWhileDisabled 0, the others here have 1. In Riot's
/// 3.11 to 3.13 replays no Flash falls inside any of 380 taunts, while Barrier, Ghost, Ignite and Exhaust do.
/// </summary>
public static class CastUnderControl312Checks
{
    [Check("spells-312-flash-is-refused-under-a-taunt-and-a-charm-and-goes-after")]
    public static void FlashUnderTaunt()
    {
        foreach (var (champion, slot) in new[] { ("Rammus", 2), ("Shen", 2), ("Galio", 3), ("Ahri", 2) })
        {
            using var match = Taunted(champion, slot, "SummonerFlash");
            var victim = match.Foe;
            TestAssert.False(Summoner(match, new Position2(victim.Position.X, victim.Position.Z + 300)), $"{champion}: Flash is refused: " + Names(victim));
            TestAssert.True(victim.SummonerCooldowns[0] <= 0 && victim.PendingCast is null, $"{champion}: and costs nothing");
            for (var i = 0; i < 200 && Held(victim); i++) match.Advance(Step);
            TestAssert.False(Held(victim), $"{champion}: the effect ends");
            match.Advance(Step);
            // Galio's burst throws nobody, and Shen's dash stops at the first champion, so nothing else holds the victim now.
            TestAssert.True(Summoner(match, new Position2(victim.Position.X, victim.Position.Z + 300)), $"{champion}: Flash goes afterwards: " + Names(victim));
        }
    }

    [Check("spells-312-other-summoner-spells-go-under-a-taunt-and-cleanse-gives-flash-back")]
    public static void OthersUnderTaunt()
    {
        foreach (var name in new[] { "SummonerBarrier", "SummonerHaste", "SummonerHeal", "SummonerBoost" })
        {
            using var match = Taunted("Rammus", 2, name);
            TestAssert.True(Summoner(match, match.Foe.Position), name + " is accepted under Puncturing Taunt");
            if (name != "SummonerBoost") continue;
            match.Advance(Step);
            TestAssert.False(Held(match.Foe), "Cleanse takes the taunt off: " + Names(match.Foe));
            match.Foe.SummonerSpells = ["SummonerFlash", "SummonerBoost"];
            match.Foe.SummonerCooldowns[0] = 0;
            TestAssert.True(Summoner(match, new Position2(match.Foe.Position.X, match.Foe.Position.Z + 300)), "and Flash goes");
        }
    }

    private static bool Held(Entity unit) => unit.Buffs.Any(buff => buff.Type is BuffType.Taunt or BuffType.Charm);

    /// <summary>The enemy (Orianna) 250 away, just taunted or charmed by the champion's own spell.</summary>
    private static Match Taunted(string champion, int slot, string summoner)
    {
        var match = new Match(champion);
        match.Foe.SummonerSpells = [summoner, "SummonerSmite"];
        match.Learn(5);
        match.Refill();
        match.Advance(0.2);
        match.Foe.Position = new Position2(match.Hero.Position.X + 250, match.Hero.Position.Z);
        TestAssert.True(champion == "Rammus" ? match.Cast(slot, match.Foe) : match.Cast(slot, at: new Position2(match.Foe.Position.X + 200, match.Foe.Position.Z)),
            champion + " casts");
        for (var i = 0; i < 90 && !Held(match.Foe); i++) match.Advance(Step);
        match.Advance(Step);
        TestAssert.True(Held(match.Foe), $"{champion} holds the enemy: " + Names(match.Foe));
        return match;
    }

    private static bool Summoner(Match match, Position2 at)
    {
        var point = new Position3(at.X, 0, at.Z);
        return match.Runtime.Spells.HandleCastRequest(match.Foe, new SpellCastRequest(0, true, point, point, 0), match.Now);
    }
}

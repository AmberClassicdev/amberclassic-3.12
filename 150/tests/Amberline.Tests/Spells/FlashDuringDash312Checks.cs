using Amberline.Core;
using Amberline.Scripting.BuildingBlocks;
using Amberline.Scripting.BuildingBlocks.Runtime;
using Amberline.Simulation.Spells;
using Amberline.Simulation.Spells.Bb;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>
/// Summoner spells during a champion's own dash in 3.12. In Riot's 3.11 to 3.13 replays Flash goes at once inside Pounce, Rocket Jump, Broken Wings,
/// Arctic Assault, Shadow Dash, Spinning Slash and Leap Strike, carries up to 400 from where the dash is, and ends the dash there with its landing
/// effects. The other summoner spells go at once too. A dash whose script takes the move bit refuses Flash.
/// </summary>
public static class FlashDuringDash312Checks
{
    private const uint AttackBit = 1, CastBit = 2, MoveBit = 4;

    private static double Gap(Position2 a, Position2 b) => Math.Sqrt((a.X - b.X) * (a.X - b.X) + (a.Z - b.Z) * (a.Z - b.Z));

    private static bool Dashing(Entity hero) => hero.ForcedMove is { Completed: false };

    private static uint Bits(Match match) => (uint)(match.Runtime.HeroStats.Snapshot(match.Hero).ActionState & 7);

    /// <summary>The champion at (7000, 7000), its dash under way toward +X; <paramref name="target"/> places the enemy and aims at it.</summary>
    private static Match Dash(string champion, int slot, double reach, bool target, Action<Match>? prepare = null)
    {
        var match = new Match(champion);
        match.Hero.SummonerSpells = ["SummonerFlash", "SummonerHaste"];
        match.Learn(3);
        match.Refill();
        match.Advance(0.2);
        prepare?.Invoke(match);
        match.Hero.Position = new Position2(7000, 7000);
        match.Hero.Facing = new Position2(1, 0);
        // Safeguard goes to an ally, every other targeted dash to the enemy.
        var (aim, other) = champion == "LeeSin" && slot == 1 ? (match.Ally, match.Foe) : (match.Foe, match.Ally);
        other.Position = new Position2(3000, 3000);
        aim.Position = target ? new Position2(7000 + reach, 7000) : new Position2(12000, 11800);
        var at = new Position2(7000 + reach, 7000);
        TestAssert.True(target ? match.Cast(slot, aim) : match.Cast(slot, at: at), $"{champion} casts slot {slot}");
        for (var i = 0; i < 90 && !Dashing(match.Hero); i++) match.Advance(Step);
        TestAssert.True(Dashing(match.Hero), $"{champion}'s dash is running");
        match.Advance(2 * Step);
        TestAssert.True(Dashing(match.Hero), $"{champion}'s dash still runs two steps later");
        return match;
    }

    /// <summary>What a dash needs before its press: Akali's charges, Nidalee's cougar form, the spell LeBlanc's Mimic copies.</summary>
    private static Action<Match>? Prepare(string champion, int slot) => (champion, slot) switch
    {
        ("Akali", 3) => match =>
        {
            for (var i = 0; i < 2; i++)
                match.Module.Buffs!.Add(new BbBuffRequest(match.Hero, match.Hero, "AkaliShadowDance", (int)BbBuffAddType.BUFF_STACKS_AND_RENEWS,
                    (int)Amberline.Core.Buffs.BuffType.AmmoStack, 4, 25000.0, 0.0, false, new BbTable(), 1, true));
        },
        ("Nidalee", 1) => match => { match.Cast(3); match.Advance(0.5); match.Refill(); },
        ("Leblanc", 3) => match =>
        {
            match.Cast(1, at: new Position2(match.Hero.Position.X + 300, match.Hero.Position.Z));
            match.Advance(6.0);
            match.Refill();
        },
        _ => null,
    };

    private static bool Summoner(Match match, int slot, Position2 at)
    {
        var point = new Position3(at.X, 0, at.Z);
        return match.Runtime.Spells.HandleCastRequest(match.Hero, new SpellCastRequest(slot, true, point, point, 0), match.Now);
    }

    private static void NoScriptFailure(Match match) =>
        TestAssert.Equal(0, match.Module.ScriptFailures.Count,
            "no script failed: " + string.Join(" | ", match.Module.ScriptFailures.Select(failure => failure.Message)));

    [Check("spells-312-flash-during-body-slam-ends-it-with-its-impact-at-the-landing")]
    public static void FlashDuringBodySlam()
    {
        using var match = Dash("Gragas", 2, 600, false);
        var hero = match.Hero;
        TestAssert.Equal(7u, Bits(match), "Body Slam leaves the client all three action bits, as in the replays");
        var from = hero.Position;
        // One enemy beside the Flash landing, one beside the end the dash would have had.
        match.Foe.Position = new Position2(from.X + 60, from.Z + 400);
        match.FarFoe.Position = new Position2(7600, 6900);
        TestAssert.True(Summoner(match, 0, new Position2(from.X, from.Z + 400)), "Flash is accepted during Body Slam");
        match.Advance(2 * Step);
        TestAssert.False(Dashing(hero), "Flash ends the dash");
        TestAssert.True(Gap(hero.Position, new Position2(from.X, from.Z + 400)) < 60, $"Gragas is at the Flash landing, not ({hero.Position.X:0}, {hero.Position.Z:0})");
        TestAssert.False(hero.Buffs.Any(buff => buff.Name == "GragasBodySlam"), "Body Slam's buff left: " + Names(hero));
        TestAssert.False(hero.AnimationLocked, "and its clip is released");
        TestAssert.True(hero.SummonerCooldowns[0] > 0 && hero.PendingCast is null, "Flash is on cooldown and nothing is held");
        match.Advance(0.5);
        TestAssert.Equal(1, HitsOn(match, "Foe").Count, "the enemy at the landing takes the impact once");
        TestAssert.Equal(0, HitsOn(match, "FarFoe").Count, "the enemy at the dash's first end takes nothing");
        TestAssert.True(match.Foe.Buffs.Any(buff => buff.Name.Contains("Slow", StringComparison.OrdinalIgnoreCase)), "and is slowed: " + Names(match.Foe));
        NoScriptFailure(match);
    }

    [Check("spells-312-action-word-during-each-dash-is-the-replays")]
    public static void ActionWordDuringDashes()
    {
        var wrong = new List<string>();
        foreach (var (champion, slot, reach, target, expected) in new (string, int, double, bool, uint)[]
                 {
                     ("Gragas", 2, 600, false, 7), ("Jax", 0, 600, true, 7), ("Sejuani", 0, 650, false, 7), ("Riven", 2, 300, false, 7),
                     ("Tristana", 1, 800, false, 7), ("Fiora", 0, 500, true, 7), ("Lucian", 2, 400, false, 7), ("Khazix", 2, 500, false, 7),
                     ("Caitlyn", 2, 700, false, 7), ("Diana", 3, 700, true, 7), ("Aatrox", 0, 600, false, 6), ("Ahri", 3, 500, false, 6),
                     ("Akali", 3, 700, true, 6), ("Corki", 1, 700, false, 6), ("Fizz", 0, 500, true, 6), ("Graves", 2, 400, false, 6),
                     ("Irelia", 0, 600, true, 6), ("Leblanc", 1, 550, false, 6), ("MonkeyKing", 2, 600, true, 6), ("Pantheon", 1, 550, true, 6),
                     ("Riven", 0, 250, false, 6), ("Shen", 2, 550, false, 6), ("Tryndamere", 2, 600, false, 6), ("Vayne", 0, 300, false, 2),
                     ("Renekton", 2, 450, false, 2), ("Fizz", 2, 400, false, 2), ("Malphite", 3, 900, false, 2), ("Maokai", 1, 600, true, 2),
                     ("XinZhao", 2, 550, true, 3), ("JarvanIV", 3, 600, true, 5), ("Shyvana", 3, 900, false, 4), ("Nidalee", 1, 375, false, 6),
                     ("Jayce", 0, 500, true, 6), ("Leblanc", 3, 550, false, 6), ("LeeSin", 1, 600, true, 6),
                 })
        {
            try
            {
                using var match = Dash(champion, slot, reach, target, Prepare(champion, slot));
                var bits = Bits(match);
                var effect = match.Hero.ForcedMove!.Effect;
                var flash = Summoner(match, 0, new Position2(match.Hero.Position.X, match.Hero.Position.Z + 400));
                // Flash's own CanCast asks for the move bit and for the cast bit.
                var allowed = (expected & (CastBit | MoveBit)) == (CastBit | MoveBit);
                match.Advance(2 * Step);
                if (bits != expected || flash != allowed || flash == Dashing(match.Hero))
                    wrong.Add($"{champion} slot {slot} ({effect}): bits {bits} for {expected}, Flash {flash} for {allowed}, dashing after {Dashing(match.Hero)}");
            }
            catch (Exception error) { wrong.Add($"{champion} slot {slot}: {error.Message}"); }
        }
        TestAssert.Equal("", string.Join(" | ", wrong), "every dash gives the replays' action word and Flash follows it");
    }

    [Check("spells-312-summoner-spell-during-a-locked-dash-goes-at-once-and-keeps-the-held-spell")]
    public static void SummonerDuringLockedDash()
    {
        using var match = Dash("Riven", 0, 250, false);
        var hero = match.Hero;
        TestAssert.True(hero.AnimationLocked, "Broken Wings locks its clip");
        TestAssert.True(match.Cast(3), "Blade of the Exile is accepted");
        TestAssert.True(hero.PendingCast is { Request.IsSummoner: false }, "and held until the landing");
        TestAssert.True(Summoner(match, 1, hero.Position), "Ghost is accepted");
        TestAssert.True(Dashing(hero) && hero.Buffs.Any(buff => buff.Name == "SummonerHaste") && hero.SummonerCooldowns[1] > 0,
            "Ghost goes at once, mid-dash: " + Names(hero));
        TestAssert.True(hero.PendingCast is { Request.IsSummoner: false }, "Blade of the Exile is still held");
        match.Advance(1.5);
        TestAssert.True(hero.PendingCast is null && hero.Buffs.Any(buff => buff.Name == "RivenFengShuiEngine"), "and goes after the landing: " + Names(hero));
        NoScriptFailure(match);
    }
}

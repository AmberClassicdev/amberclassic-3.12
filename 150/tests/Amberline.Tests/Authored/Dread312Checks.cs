using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Fiddlesticks's Dread takes no magic resist from Baron Nashor, Dragon and Vilemaw (V3.10).</summary>
public static class Dread312Checks
{
    [Check("scripting.fiddlesticks-312-dread-leaves-the-epic-monsters")]
    public static void DreadLeavesTheEpicMonsters()
    {
        using var match = new Match("FiddleSticks", foeChampion: "Orianna");
        match.Hero.Position = new Position2(7000, 7000);
        var wolf = Monster(match, "GiantWolf", new Position2(7200, 7000));
        var epic = new[] { "Dragon", "Worm", "TT_Spiderboss" }.Select(name => Monster(match, name, new Position2(7000, 7200))).ToArray();
        match.Advance(1.5);
        TestAssert.True(Buff(wolf, "ParanoiaMissChance") is not null, "an ordinary monster loses magic resist");
        foreach (var monster in epic) TestAssert.True(Buff(monster, "ParanoiaMissChance") is null, $"{monster.Name} does not");
    }

    private static Entity Monster(Match match, string character, Position2 at)
    {
        var unit = new Entity(match.Runtime.World.Allocate(UnitType.Monster), EntityKind.Neutral, UnitType.Monster, Team.Neutral, at)
        {
            Name = character, Health = 3000, MaxHealth = 3000, SpellBlock = 50, Created = true, Visible = true,
        };
        match.Runtime.World.Register(unit);
        match.Log.Name(unit, character);
        return unit;
    }
}

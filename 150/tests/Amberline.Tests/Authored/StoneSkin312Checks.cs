using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Stone Skin gives 4 per enemy champion in sight at level 1, 2 on the Twisted Treeline (V3.12).</summary>
public static class StoneSkin312Checks
{
    [Check("scripting.wukong-312-stone-skin-gives-less-on-the-twisted-treeline")]
    public static void StoneSkinFollowsTheMap()
    {
        TestAssert.Near(4.0, ArmorFromOneEnemy(GameMaps.Normal), 0.01, "on Summoner's Rift");
        TestAssert.Near(2.0, ArmorFromOneEnemy(10), 0.01, "on the Twisted Treeline");
    }

    private static double ArmorFromOneEnemy(int map)
    {
        var paths = GameData.Default.Paths;
        GameData.ConfigureDefault(paths.ForMap(map));
        try
        {
            using var match = new Match("MonkeyKing", mapId: map);
            match.Hero.Position = new Position2(7000, 7000);
            match.Foe.Position = new Position2(12000, 12000);
            match.Advance(1.5);
            var alone = match.Hero.Armor;
            match.Foe.Position = new Position2(7300, 7000);
            match.Advance(1.5);
            return match.Hero.Armor - alone;
        }
        finally
        {
            GameData.ConfigureDefault(paths);
        }
    }
}

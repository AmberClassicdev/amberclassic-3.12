using Amberline.Core;
using Amberline.Data;

namespace Amberline.Tests;

/// <summary>The 3.12 sheets carry values of their own for the Crystal Scar (map 8) and the Twisted Treeline (map 10).</summary>
public static class MapValues312Checks
{
    [Check("data.map-values-312-cooldowns-follow-the-map")]
    public static void CooldownsFollowTheMap()
    {
        var paths = GameData.Default.Paths;
        var rift = new GameData(paths.ForMap(GameMaps.Normal));
        var scar = new GameData(paths.ForMap(GameMaps.CrystalScar));
        var treeline = new GameData(paths.ForMap(10));
        foreach (var (spell, onRift, onScar, onTreeline) in new[]
                 {
                     ("JudicatorIntervention", 90.0, 100.0, 100.0), ("LuluR", 110.0, 120.0, 120.0),
                     ("UndyingRage", 110.0, 110.0, 120.0), ("RiftWalk", 7.0, 9.0, 7.0), ("slashCast", 13.0, 13.0, 15.0),
                     ("YorickRavenous", 10.0, 8.0, 10.0),
                 })
        {
            TestAssert.Near(onRift, rift.Spell(spell, 1).Cooldowns[0], 0.001, spell + " on Summoner's Rift");
            TestAssert.Near(onScar, scar.Spell(spell, 1).Cooldowns[0], 0.001, spell + " on the Crystal Scar");
            TestAssert.Near(onTreeline, treeline.Spell(spell, 1).Cooldowns[0], 0.001, spell + " on the Twisted Treeline");
        }
    }
}

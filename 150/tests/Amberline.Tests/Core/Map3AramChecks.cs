using Amberline.Core;
using Amberline.Data;
using Amberline.Simulation.Ai;
using Amberline.Simulation.Minions;

namespace Amberline.Tests.Core;

/// <summary>
/// 1.0.0.150 ARAM: the Proving Grounds' ARAM (AIR's map 7) is LEVELS/Map3 in the mode ARAM, played with the map's own data. Its level
/// script asks GetGameMode() and takes its ARAM branch: CreateLevelProps' ARAM turrets (ARAM{Order,Chaos}Turret{Front,Inhib,Nexus,Shrine}),
/// three melee and three caster minions a wave from 60 s, NeutralMinionSpawn's four OdinShieldRelic camps (the health relics) from 220 s,
/// and the ApplyAramBuff timer one second in. The rules are Map3's files: Constants.var (ai_StartingGold 1375, ambient experience),
/// bounty.inibin's [ARAM] section, Items.inibin's unpurchasable list.
/// </summary>
public static class Map3AramChecks
{
    /// <summary>
    /// The minions of ARAM grow with the match: Map3's UpgradeMinionTimer, every 150 s outside the tutorial, raises entry 1 of the script's
    /// bonus lists, the one GetMinionSpawnInfo reads for its single lane. Riot's ARAM game (1.0.0.151 replay 8ee38b94) paid 26, 26.5, 27,
    /// 27.5 gold for the melee minions of its successive 150 s and 19, 19.5, 20, 20.5 for the casters.
    /// </summary>
    [Check("map3.aram-minions-grow-every-150-seconds", Serial = true)]
    public static void AramMinionsGrowEvery150Seconds()
    {
        var previous = GameData.Default.Paths;
        GameMaps.AramMatch = true;
        var paths = GameDataPaths.Default.ForMap(GameMaps.Tutorial);
        GameData.ConfigureDefault(paths);
        try
        {
            var level = new Amberline.Simulation.Ai.LevelScriptHost(new WorldState(), new Amberline.Simulation.Ai.AiScriptCatalog(paths));
            level.OnLevelInit(0.0);
            foreach (var (time, upgrades) in new[] { (149.0, 0), (151.0, 1), (301.0, 2), (751.0, 5) })
            {
                level.AdvanceTo(time);
                foreach (var team in new[] { Team.Order, Team.Chaos })
                {
                    var melee = level.EconomyOf(team, "C").StatsOf(MinionType.Melee, team);
                    var caster = level.EconomyOf(team, "C").StatsOf(MinionType.Caster, team);
                    TestAssert.Near(26.0 + 0.5 * upgrades, melee.GoldReward, 1e-9, $"{team} melee gold at {time} s");
                    TestAssert.Near(19.0 + 0.5 * upgrades, caster.GoldReward, 1e-9, $"{team} caster gold at {time} s");
                    TestAssert.Near(MinionDefinitions.BaseStats(MinionType.Melee, team).MaxHealth + 20.0 * upgrades, melee.MaxHealth, 1e-6,
                        $"{team} melee health at {time} s (MELEE_HEALTH_UPGRADE 20)");
                }
            }
        }
        finally
        {
            GameMaps.AramMatch = false;
            GameData.ConfigureDefault(previous);
        }
    }

}

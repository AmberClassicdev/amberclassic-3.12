using Amberline.Core;
using Amberline.Network.Protocol;

namespace Amberline.Simulation.Maps;

/// <summary>
/// The level props Riot's server creates in the spawn burst (SpawnLevelProp, 150 0xCD), after the turrets and before EndSpawn: the shopkeepers,
/// the Yonkeys of Summoner's Rift and the braziers, chains and gears of the Twisted Treeline. Every one is branch 1 (placed at the scene
/// spawner of its name), team 300, node 0x40; the facing's first float is the angle in degrees, the other two are 0.
/// Sources: Summoner's Rift, the 1.0.0.150 spectator replay 97b41d48 (the same four props in the two 1.0.0.150 player replays); the Twisted
/// Treeline, the three 1.0.0.151 spectator replays (0b45a6be, 6204835c, 8c52f4f3). The 1.0.0.151 notes do not touch the Twisted Treeline's
/// scenery, and each of the fourteen props whose <c>.sco</c> the 1.0.0.150 client ships sits at its CentralPoint plus the offset below, to the
/// hundredth. The Proving Grounds (map 3) has no 1.0.0.150 replay: the only one is a 1.0.0.151 ARAM whose two shopkeepers stand about 80
/// units from the 150 client's <c>.sco</c> with their names swapped, so map 3 sends none, as before. The Crystal Scar's
/// go out with <c>DominionProps</c>, which plays their clips.
/// </summary>
public static class MapLevelProps
{
    public const byte NodeId = 0x40;
    public const uint NeutralTeam = 300;

    /// <summary>One prop as Riot's server sent it: name, prop (the character), position, facing in degrees, offset.</summary>
    public sealed record Prop(string Name, string PropName, Position3 Position, double FacingDegrees, Position3 Offset, int Skin = 0,
        double FacingY = 0.0, double FacingZ = 0.0)
    {
        public uint NetId => MapDefinitions.BuildingNetId(Name);
    }

    private static Prop P(string name, string prop, double x, double y, double z, double facing, double ox, double oy, double oz,
        int skin = 0, double facingY = 0.0, double facingZ = 0.0) =>
        new(name, prop, new Position3(x, y, z), facing, new Position3(ox, oy, oz), skin, facingY, facingZ);

    /// <summary>Summoner's Rift, in Riot's order.</summary>
    public static readonly IReadOnlyList<Prop> SummonersRift =
    [
        P("LevelProp_Yonkey", "Yonkey", 12710.18, 50.41, 14155.59, 66, 122.22, -33.33, -133.33),
        P("LevelProp_ShopMale1", "ShopMale", -99.56, 191.4, 855.66, 158, 0, 0, 0),
        P("LevelProp_ShopMale", "ShopMale", 13357.51, 194.97, 14267.9, 224, 33.33, 0, -44.44),
        P("LevelProp_Yonkey1", "Yonkey", -98.28, 109.89, 1724.72, 30, -11.11, 0, -22.22),
    ];

    /// <summary>The Twisted Treeline, in Riot's order.</summary>
    public static readonly IReadOnlyList<Prop> TwistedTreeline =
    [
        P("LevelProp_TT_Shopkeeper1", "TT_Shopkeeper", 14169.09, 178.19, 7916.99, 150, 22.22, 33.33, -66.67),
        P("LevelProp_TT_Shopkeeper", "TT_Shopkeeper", 1241.67, 184.22, 7916.24, 208, -66.67, 22.22, -55.56),
        P("LevelProp_TT_Chains_Bot_Lane", "TT_Chains_Bot_Lane", 3624.28, -100.44, 3730.97, 0, 88.89, -33.33, 66.67),
        P("LevelProp_TT_Nexus_Gears", "TT_Nexus_Gears", 3000.0, 19.51, 7289.68, 0, 0, 144.44, 0),
        P("LevelProp_TT_Brazier1", "TT_Brazier", 1372.04, 580.1, 5049.91, 134, 11.11, 288.89, -22.22),
        P("LevelProp_TT_Brazier2", "TT_Brazier", 390.24, 663.78, 6517.92, 0, -33.33, 277.78, -11.11),
        P("LevelProp_TT_Brazier3", "TT_Brazier", 399.42, 692.22, 8021.06, 0, -22.22, 300.0, 0),
        P("LevelProp_TT_Brazier4", "TT_Brazier", 1314.29, 582.84, 9495.58, 48, -33.33, 277.78, 22.22),
        P("LevelProp_TT_Speedshrine_Gears", "TT_Speedshrine_Gears", 7706.31, -124.93, 6720.39, 0, 0, 0, 0),
        P("LevelProp_TT_Brazier5", "TT_Brazier", 14091.11, 582.84, 9530.34, 120, 11.11, 277.78, 0),
        P("LevelProp_TT_Brazier6", "TT_Brazier", 14990.46, 675.81, 8053.91, 0, -22.22, 266.67, -11.11),
        P("LevelProp_TT_Brazier7", "TT_Brazier", 15016.35, 664.7, 6532.84, 0, -11.11, 255.56, -11.11),
        P("LevelProp_TT_Brazier8", "TT_Brazier", 14102.99, 580.5, 5098.37, 36, 0, 244.44, 11.11),
        P("LevelProp_TT_Chains_Order_Base", "TT_Chains_Order_Base", 3778.36, -496.07, 7573.52, 0, -233.33, -333.33, 277.78),
        P("LevelProp_TT_Chains_Xaos_Base", "TT_Chains_Xaos_Base", 11636.06, -551.63, 7618.67, 0, 200.0, -388.89, 333.33),
        P("LevelProp_TT_Chains_Order_Periph", "TT_Chains_Order_Periph", 759.18, 507.99, 4740.94, 0, -155.56, 44.44, 222.22),
        P("LevelProp_TT_Nexus_Gears1", "TT_Nexus_Gears", 12392.03, -2.71, 7244.36, 180, -44.44, 122.22, -122.22),
    ];

    /// <summary>
    /// The Howling Abyss, in the order of Riot's server: three 3.11 ARAM spectator replays, the same 34 creates in each. No ARAM replay of
    /// 3.12 is at hand.
    /// </summary>
    public static readonly IReadOnlyList<Prop> HowlingAbyss =
    [
        P("LevelProp_HA_AP_HeroTower", "HA_AP_HeroTower", 1637.69, -3986.07, 6079.68, 316, 0, -1000, 0),
        P("LevelProp_HA_AP_Chains_Long", "HA_AP_Chains_Long", 2883.21, 86.13, 5173.61, 324, -88.89, 355.56, -100),
        P("LevelProp_HA_AP_BridgeLaneStatue1", "HA_AP_BridgeLaneStatue", 4904.28, 92.06, 3607.45, 134, -122.22, 177.78, 111.11, skin: 1),
        P("LevelProp_HA_AP_Poro4", "HA_AP_Poro", 10655.31, -375.02, 8387.44, 222, 266.67, -55.56, -11.11),
        P("LevelProp_HA_AP_Chains_Long2", "HA_AP_Chains_Long", 5139.61, 97.24, 2801.75, 314, 155.56, 366.67, -322.22, skin: 1),
        P("LevelProp_HA_AP_Hermit", "HA_AP_Hermit", 11218.75, -164.44, 12037.22, 136, 88.89, 44.44, 30),
        P("LevelProp_HA_AP_Chains6", "HA_AP_Chains", 6074.84, 87.97, 3868.25, 318, -77.78, 222.22, -44.44, skin: 1),
        P("LevelProp_HA_AP_Chains4", "HA_AP_Chains", 7492.48, 76.86, 5250.15, 320, -22.22, 211.11, 22.22, skin: 1),
        P("LevelProp_HA_AP_BridgeLaneStatue4", "HA_AP_BridgeLaneStatue", 9189.3, 79.75, 7740.73, 134, -133.33, 144.44, 122.22, skin: 1),
        P("LevelProp_HA_AP_BridgeLaneStatue2", "HA_AP_BridgeLaneStatue", 6321.73, 88.66, 5004.74, 134, -144.44, 155.56, 144.44, skin: 1),
        P("LevelProp_HA_AP_ShpNorth", "HA_AP_ShpNorth", 10811.74, -217.85, 11978.4, 292, -211.11, -111.11, -144.44),
        P("LevelProp_HA_AP_Poro2", "HA_AP_Poro", 5644.62, -732.7, 7807.11, 34, -88.89, 0, 0),
        P("LevelProp_HA_AP_Chains_Long3", "HA_AP_Chains_Long", 7724.47, 86.13, 9869.2, 314, -33.33, 355.56, 166.67, skin: 1),
        P("LevelProp_HA_AP_ShpSouth", "HA_AP_ShpSouth", 521.21, -186.66, 1913.01, 316, 66.67, 22.22, 11.11),
        P("LevelProp_HA_AP_BridgeLaneStatue5", "HA_AP_BridgeLaneStatue", 7918.95, 77.49, 9124.25, 316, 111.11, 144.44, -111.11, skin: 1),
        P("LevelProp_HA_AP_Poro3", "HA_AP_Poro", 11036.81, -732.7, 12432.21, 166, 44.44, 0, 0),
        P("LevelProp_HA_AP_Chains_Long1", "HA_AP_Chains_Long", 9939.94, 69.55, 7628.73, 320, 111.11, 300, -111.11),
        P("LevelProp_HA_AP_Poro6", "HA_AP_Poro", 6753.81, 48.33, 5412.72, 130, -22.22, -11.11, 0),
        P("LevelProp_HA_AP_Cutaway", "HA_AP_Cutaway", 7815.47, -222.18, 7517.72, 314, -722.22, 177.78, 244.44),
        P("LevelProp_HA_AP_BridgeLaneStatue8", "HA_AP_BridgeLaneStatue", 3633.1, 87.18, 4999.51, 316, 144.44, 155.56, -144.44, skin: 1),
        P("LevelProp_HA_AP_BridgeLaneStatue7", "HA_AP_BridgeLaneStatue", 5055.85, 86.28, 6352.38, 318, 144.44, 155.56, -166.67, skin: 1),
        P("LevelProp_HA_AP_PeriphBridge", "HA_AP_PeriphBridge", -500.2, -8219.08, 17371.6, 334, -611.11, 322.22, 88.89, skin: 1),
        P("LevelProp_HA_AP_Viking", "HA_AP_Viking", 515.81, -97.77, 1919.17, 130, 77.78, 111.11, 22.22),
        P("LevelProp_HA_AP_BridgeLaneStatue3", "HA_AP_BridgeLaneStatue", 7777.08, 84.45, 6377.46, 136, -122.22, 155.56, 133.33, skin: 1),
        P("LevelProp_HA_AP_BridgeLaneStatue6", "HA_AP_BridgeLaneStatue", 6489.38, 88.21, 7746.42, 316, 144.44, 155.56, -155.56, skin: 1),
        P("LevelProp_HA_AP_Chains1", "HA_AP_Chains", 3931.23, 87.97, 6102.56, 314, -22.22, 222.22, -66.67),
        P("LevelProp_HA_AP_Poro", "HA_AP_Poro", 411.75, 751.82, 515.71, 136, -44.44, -11.11, -77.78, facingY: 6, facingZ: 8),
        P("LevelProp_HA_AP_Hermit_Robot1", "HA_AP_Hermit_Robot", 11196.52, -208.88, 12129.44, 160, 66.67, 0, 122.22),
        P("LevelProp_HA_AP_BannerMidBridge", "HA_AP_BannerMidBridge", 7088.87, -757.5, 5605.6, 316, -44.44, 111.11, 33.33),
        P("LevelProp_HA_AP_Chains5", "HA_AP_Chains", 8959.61, 87.97, 6577.54, 316, -33.33, 222.22, -77.78, skin: 1),
        P("LevelProp_HA_AP_Poro5", "HA_AP_Poro", 12556.9, -861.42, 9949.37, 182, -288.89, -22.22, 244.44),
        P("LevelProp_HA_AP_Chains3", "HA_AP_Chains", 6770.92, 65.75, 8888.64, 316, -33.33, 200, -33.33),
        P("LevelProp_HA_AP_Chains2", "HA_AP_Chains", 5348.3, 76.86, 7505.37, 316, 11.11, 211.11, 0),
        P("LevelProp_HA_AP_Poro1", "HA_AP_Poro", 2141.12, -113.36, 4335.27, 208, -333.33, -55.56, 0),
    ];

    /// <summary>The Crystal Scar, in the order of Riot's server: six 3.11 Dominion replays, the same 17 creates in each. DominionProps sends them.</summary>
    public static readonly IReadOnlyList<Prop> CrystalScar =
    [
        P("LevelProp_Odin_Windmill_Gears", "Odin_Windmill_Gears", 6946.14, -122.93, 11918.93, 0, 11.11, 77.78, -122.22),
        P("LevelProp_Odin_Windmill_Propellers", "Odin_Windmill_Propellers", 6922.03, -259.16, 11940.54, 0, -22.22, 0, -111.11),
        P("LevelProp_Odin_Lifts_Buckets", "Odin_Lifts_Buckets", 2123.78, -122.93, 8465.21, 0, 188.89, 77.78, 444.44),
        P("LevelProp_Odin_Lifts_Crystal", "Odin_Lifts_Crystal", 1578.10, -78.49, 7505.59, 12, -233.33, 100.00, -544.44),
        P("LevelProp_OdinRockSaw02", "OdinRockSaw", 5659.90, -11.82, 1016.48, 40, 233.33, 133.33, -77.78),
        P("LevelProp_OdinRockSaw01", "OdinRockSaw", 2543.82, -56.27, 1344.96, 0, -122.22, 111.11, -744.44),
        P("LevelProp_Odin_Drill", "Odin_Drill", 11992.03, 343.73, 8547.80, 244, 33.33, 311.11, 0),
        P("LevelProp_Odin_SoG_Order", "Odin_SoG_Order", 266.77, 139.93, 3904.00, 0, -288.89, 122.22, -188.89),
        P("LevelProp_OdinClaw", "OdinClaw", 5187.91, 261.55, 2122.26, 0, 422.22, 255.56, -200.00),
        P("LevelProp_SwainBeam1", "SwainBeam", 7207.07, 461.55, 1995.80, 360, -422.22, 355.56, -311.11),
        P("LevelProp_SwainBeam2", "SwainBeam", 8142.41, 639.32, 2716.43, 152, -222.22, 444.44, -88.89),
        P("LevelProp_SwainBeam3", "SwainBeam", 9885.08, 350.43, 3339.19, 54, 144.44, 300.00, -155.56),
        P("LevelProp_Odin_SoG_Chaos", "Odin_SoG_Chaos", 13623.64, 117.70, 3884.62, 0, 288.89, 111.11, -211.11),
        P("LevelProp_OdinCrane", "OdinCrane", 10287.53, -145.16, 10776.92, 52, -22.22, 66.67, 0),
        P("LevelProp_OdinCrane1", "OdinCrane", 9418.10, -189.60, 12105.37, 118, 0, 44.44, 0),
        P("LevelProp_Odin_SOG_Order_Crystal", "Odin_SOG_Order_Crystal", 1618.31, 336.95, 4357.87, 0, -122.22, 277.78, -122.22),
        P("LevelProp_Odin_SOG_Chaos_Crystal", "Odin_SOG_Chaos_Crystal", 12307.63, 225.83, 4535.65, 214, 144.44, 222.22, -33.33),
    ];

    /// <summary>The props of a map (1 Summoner's Rift, 10 the Twisted Treeline, 12 the Howling Abyss); none for the others.</summary>
    public static IReadOnlyList<Prop> For(int mapId) => mapId switch
    {
        1 => SummonersRift,
        10 => TwistedTreeline,
        12 => HowlingAbyss,
        _ => [],
    };

    /// <summary>The spawn burst's creates for a map.</summary>
    public static IReadOnlyList<PlaintextPacket> SpawnPackets(int mapId) =>
        For(mapId).Select(prop => LevelPropPackets.Create(prop.NetId, NodeId, prop.Position,
            new Position3(prop.FacingDegrees, prop.FacingY, prop.FacingZ), prop.Offset, NeutralTeam, branch: 1, raw51: 0, prop.Name, prop.PropName, prop.Skin)).ToArray();
}

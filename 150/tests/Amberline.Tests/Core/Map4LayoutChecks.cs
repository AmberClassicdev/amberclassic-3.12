using Amberline.Core;
using Amberline.Data;
using Amberline.Network.Protocol;
using Amberline.Network.Sessions;
using Amberline.Simulation.Ai;
using Amberline.Simulation.Combat;
using Amberline.Simulation.Items;
using Amberline.Simulation.Neutral;

namespace Amberline.Tests;

/// <summary>
/// Batch 545 (TT-2): Map4 (Twisted Treeline) sets up from its shipped scene (<see cref="MapLayout.FromScene"/>). The expected numbers are
/// lane B's independent reading of the same files (.artifacts/overnight-20261101/analysis-B-evidence: Map4-scb-centralpoints.txt from
/// scb_central.py, Map4-CreateLevelProps.disasm.txt), LEVELS/Map4/Scene/CFG/ObjectCFG.cfg and Constants.var bar_MaxHP. The layouts are
/// built from explicit paths, so the check leaves the process default alone.
/// </summary>
public static class Map4LayoutChecks
{
    /// <summary>
    /// Batch 704: on every shipped map, each building the server keys by the CRC of its name (the shops, nexuses and inhibitors,
    /// <see cref="MapDefinitions.BuildingNetId"/>) carries the client's exact spelling: the line of the map's Scene/room.dsc, the scene list
    /// the client loads (Map4's purple shop is <c>chaosShop01</c> there, its file ChaosShop01.SCB).
    /// </summary>
    [Check("map4.building-names-are-the-client-spelling-on-every-map")]
    public static void BuildingNamesAreTheClientSpellingOnEveryMap()
    {
        foreach (var mapId in new[] { GameMaps.Normal, GameMaps.Tutorial, GameMaps.TwistedTreeline2012, GameMaps.CrystalScar })
        {
            var paths = GameDataPaths.Default.ForMap(mapId);
            var listed = File.ReadAllLines(paths.Under("LEVELS", paths.MapName, "Scene", "room.dsc"))
                .Where(line => line.Trim().Length > 0).Select(line => Path.GetFileNameWithoutExtension(line.Trim().Split(' ')[0]))
                .ToHashSet(StringComparer.Ordinal);
            var layout = MapLayout.For(paths);
            foreach (var name in new[] { layout.ShopName(Team.Order), layout.ShopName(Team.Chaos) }
                         .Concat(layout.Nexuses.Select(nexus => nexus.Name)).Concat(layout.Inhibitors.Select(inhibitor => inhibitor.Name)))
                TestAssert.True(listed.Contains(name), $"map {mapId}: {name} is the client's spelling (room.dsc)");
        }
    }

    private static bool ContainsFloat(byte[] bytes, float value)
    {
        for (var offset = 0; offset + 4 <= bytes.Length; offset++)
            if (BitConverter.ToSingle(bytes, offset) == value) return true;
        return false;
    }

    private static void Near(double x, double z, Position2 actual, string label, double tolerance = 1e-3)
    {
        TestAssert.Near(x, actual.X, tolerance, label + " X");
        TestAssert.Near(z, actual.Z, tolerance, label + " Z");
    }
}

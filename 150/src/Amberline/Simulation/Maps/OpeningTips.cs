using Amberline.Core;

namespace Amberline.Simulation.Maps;

/// <summary>
/// The tips each player reads at the start of a match on the Crystal Scar and the Howling Abyss. Source: S2C_HandleTipUpdate in all six 3.11 replays
/// of these maps (four of map 8, two of map 12), same texts and ids in each; the times are their medians, 0.1 s apart at most (removal on map 8: 80.0 to
/// 81.0). The 3.12 client still ships the texts (fontconfig, game_odin_tip_* and game_aram_tip_*) and the notes up to V3.12 name no change. It also ships
/// game_treeline_tip_* for the Twisted Treeline: no replay of that map gives their times, so they are not sent.
/// </summary>
public static class OpeningTips
{
    /// <summary>One line of the schedule: a tip shown, or removed when it has no name. The keys are the prefix, "text" or "title", and the name.</summary>
    public sealed record Step(double HudTime, uint TipId, string Prefix = "", string Name = "")
    {
        public bool Shows => Name.Length > 0;
        public string Text => $"{Prefix}_text_{Name}";
        public string Title => $"{Prefix}_title_{Name}";
    }

    public static IReadOnlyList<Step> For(int mapId) => mapId switch
    {
        GameMaps.CrystalScar =>
        [
            new(15.7, 1, "game_odin_tip", "capture"), new(30.2, 2, "game_odin_tip", "interrupt"), new(45.7, 3, "game_odin_tip", "victory"),
            new(80.9, 1), new(80.9, 2), new(80.9, 3),
        ],
        GameMaps.HowlingAbyss => [new(5.3, 1, "game_aram_tip", "buying"), new(10.5, 2, "game_aram_tip", "noheal"), new(50.9, 2), new(50.9, 1)],
        _ => [],
    };
}

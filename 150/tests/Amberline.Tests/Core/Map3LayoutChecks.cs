using Amberline.Core;
using Amberline.Data;

namespace Amberline.Tests;

/// <summary>
/// Batch 563 (Basic Tutorial, phase 1): map 3 sets up from its shipped scene (<see cref="MapLayout.FromScene"/>). 1.0.0.150 copy of
/// host/'s check (fixed on the 1.0.0.132 Map3): the 150 LEVELS/Map3 is the Proving Grounds that ARAM is played on, a new scene. The numbers
/// are that scene's (Scene/*.SCB central points), CreateLevelProps.luaobj's CreateLevelPropsTutorial (the three tutorial rows, towers 3, 4
/// and 3), Scene/CFG/ObjectCFG.cfg (HQ mMaxHPTutorial 1800, mBaseStaticHPRegen 20) and Constants.var bar_MaxHPTutorial (1500).
/// </summary>
public static class Map3LayoutChecks
{
    /// <summary>
    /// 1.0.0.150: the Basic Tutorial reads Map3's tutorial sections (the 150 client's strings EXPTutorial, TimeDeadPerLevelTutorial,
    /// ai_AmbientXPAmountTutorial), which hold the 1.0.0.132 tutorial's numbers; the plain sections are the ARAM game's.
    /// </summary>
    [Check("map3.tutorial-reads-the-tutorial-curve-death-times-and-ambient-experience")]
    public static void TheTutorialReadsItsOwnSections()
    {
        TestAssert.False(GameMaps.AramMatch, "the check builds the Basic Tutorial, not an ARAM game");
        var rules = Amberline.Simulation.Combat.MapProgressionRules.Load(GameDataPaths.Default.ForMap(GameMaps.Tutorial));
        TestAssert.Near(100.0, rules.ExperienceThreshold(2), 0.0, "EXPTutorial*Level2 (EXP*Level2 is ARAM's 1)");
        TestAssert.Near(6200.0, rules.ExperienceThreshold(3), 0.0, "EXPTutorial*Level3");
        TestAssert.Near(40.0, rules.BaseDeathTime(1), 0.0, "TimeDeadPerLevelTutorial*Level01 (TimeDeadPerLevel is ARAM's 8)");
        TestAssert.Near(3500000.0, rules.BaseDeathTime(5), 0.0, "TimeDeadPerLevelTutorial*Level05");
        var constants = new GameData(GameDataPaths.Default.ForMap(GameMaps.Tutorial)).LevelConstants.Values;
        TestAssert.Near(0.0, constants["ai_AmbientXPAmountTutorial"], 0.0, "the tutorial's ambient experience");
        TestAssert.Near(5.0, constants["ai_AmbientXPAmount"], 0.0, "the ARAM game's");
    }

    private static void Near(double x, double z, Position2 actual, string what)
    {
        TestAssert.Near(x, actual.X, 1e-3, what + " X");
        TestAssert.Near(z, actual.Z, 1e-3, what + " Z");
    }
}

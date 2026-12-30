using Amberline.Simulation.Bots.Brains;

namespace Amberline.Tests.Bots;

public static partial class BrainChecks
{
    [Check("brain.312-who-plays-the-learned-bots")]
    public static void WhoPlaysTheLearnedBots()
    {
        static string Told(BotTuning tuning) => System.Text.Json.JsonSerializer.Serialize(tuning with { Name = "" });
        var set = BotTuning.Load(null);
        // tools/selfplay/linux/versions.json: the versions as they won, and the hard bots before them.
        var versions = BotTuning.Load(WorkspaceFiles.Find(Path.Combine("tools", "selfplay", "linux", "versions.json")));
        TestAssert.True(versions.Error is null, $"the versions load ({versions.Error})");
        foreach (var (mode, version, before) in new[] { ("rift", "gen7", "avant-rift"), ("treeline", "tt1", "avant-tt"), ("aram", "aram2", "avant-aram"), ("dominion", "dominion1", "avant-dominion") })
        {
            TestAssert.Equal(Told(versions[version, mode]), Told(set["hard", mode]), $"the hard bots play the version that won ({mode})");
            TestAssert.True(set["hard", mode] is { FairEyes: true, DodgeReaction: >= 0.2, Gen1: false, Emboldens: false, Name: "hard" }, $"with a person's eyes and reaction ({mode})");
            TestAssert.True(Told(versions[before, mode]) != Told(set["hard", mode]), $"not the ones before ({mode})");
        }
        var advice = TeamAdvice.Of(set["hard", "rift"].Advice);
        TestAssert.True(set["hard", "rift"].Advice == "gen-7" && ReferenceEquals(advice, TeamAdvice.Of("gen-7")) && advice.Doubt == 0.0, "the server carries what they learned");
        TestAssert.True(!ReferenceEquals(advice, TeamAdvice.Of("gen-5")), "and what the ones before had");
        foreach (var mode in BotTuning.Modes)
            foreach (var name in new[] { "easy", "normal" })
                TestAssert.Equal(Told(set[name] with { Gen1 = true, Emboldens = true }), Told(set[name, mode]), $"{name} plays {mode} as before");
    }

    [Check("brain.150-rework-styles")]
    public static void ReworkStyles()
    {
        var hard = BotTuning.Hard with { Rework = true };
        // A style is drawn from the match's draw, the same one again for the same draw, or named; it moves the numbers of its player only.
        var names = Enumerable.Range(1, 200).Select(k => new UtilityBrain(7, hard, (uint)k, ChampionClass.Fighter).Style!.Name).ToList();
        TestAssert.True(names.Distinct().Count() == BotStyle.All.Count, "every style is drawn");
        TestAssert.Equal(names[4], new UtilityBrain(9, hard, 5, ChampionClass.Fighter).Style!.Name, "by the match's draw");
        var bold = new UtilityBrain(1, hard with { Style = "aggressive" });
        TestAssert.True(bold.Tuning.AllinHealthFloor < hard.AllinHealthFloor && bold.Tuning.AimError == hard.AimError, "bolder, no better aim");
        TestAssert.True(new UtilityBrain(1, hard with { Style = "none" }).Style is null && new UtilityBrain(1, BotTuning.Hard).Style is null, "none asked for, none given");
    }
}

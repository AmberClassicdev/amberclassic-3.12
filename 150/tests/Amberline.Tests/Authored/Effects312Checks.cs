using Amberline.Core;
using Amberline.Simulation;
using static Amberline.Tests.BbM3;

namespace Amberline.Tests;

/// <summary>Effects of 3.12: each name is one the 3.12 file of the script preloads, and its anchor is the one of the 3.12 replays.</summary>
public static class Effects312Checks
{
    private const string None = "", Hero = "hero", Foe = "foe";

    private static readonly (string Champion, int Skin, int Slot, bool OnHero, (string Name, string Bind, string Target)[] Expected, string[] Absent)[] Casts =
    [
        ("Akali", 0, 1, true, [("temp_akalipoof2", None, Hero)], []),
        ("Amumu", 0, 3, true, [("cursebandages_cas1", None, None)], []),
        ("Annie", 0, 0, false, [("annie_q_tar", Foe, Foe), ("annie_q_tar_02", Foe, Foe)], ["DisintegrateHit_tar", "Disintegrate_hit"]),
        ("Annie", 5, 1, false, [("annie_skin05_w_buf", Foe, Foe)], ["annie_w_buf"]),
        ("Annie", 0, 3, false, [("annie_r_cas", None, Hero)], ["InfernalGuardian_tar", "SunfireCapeAura_tar"]),
        ("Annie", 9, 3, false, [("annie_skin09_r_cas", None, Hero)], ["annie_r_cas"]),
        ("Anivia", 5, 1, false, [("anivia_skn5_wallburst", None, None)], ["cryo_crystalize"]),
        ("Darius", 0, 0, true, [("darius_q_aoe_cast_mist", Hero, Hero), ("darius_atomic_mist_02", Hero, Hero)], []),
        ("Darius", 0, 1, true, [("darius_w_activate_zaunknight", Hero, Hero), ("darius_frost_mist", Hero, Hero), ("darius_w_weapon_02_norse_king", Hero, Hero), ("darius_atomic_mist", Hero, Hero)], []),
        ("Ezreal", 0, 0, false, [("ezreal_bow", Hero, None)], []),
        ("Ezreal", 0, 1, false, [("ezreal_bow_yellow", Hero, None)], []),
        ("Ezreal", 0, 3, false, [("ezreal_bow_huge", Hero, None)], []),
        ("Ezreal", 5, 3, false, [], ["ezreal_bow_huge"]),
        ("FiddleSticks", 0, 0, false, [("terrify_tar", Foe, Foe), ("terrify_cas", Hero, None), ("loc_fear", Foe, Foe)], ["Global_Fear"]),
        ("JarvanIV", 0, 0, false, [("jarvandragonstrike_hit_sound", Foe, Foe)], ["jarvan_lubu_dragonstrike_hit_sound"]),
        ("JarvanIV", 5, 0, false, [("jarvan_lubu_dragonstrike_hit_sound", Foe, Foe)], ["jarvandragonstrike_hit_sound"]),
        ("Katarina", 7, 0, false, [("katarina_xmas_bouncingblades_tar", Foe, Foe), ("katarina_xmas_daggered", Foe, Foe)], ["katarina_daggered"]),
        ("Katarina", 7, 2, false, [("katarina_shadowstep_xmas_return", None, Hero)], ["katarina_shadowStep_return"]),
        ("Leblanc", 0, 2, false, [("leblanc_shackle_indicator", Foe, Foe)], []),
        ("Malphite", 0, 0, false, [("SeismicShard_tar", Foe, Foe)], []),
        ("Rammus", 0, 2, false, [("loc_taunt", Foe, None), ("global_taunt", Foe, Foe)], []),
        ("Udyr", 0, 1, true, [("udyr_turtlestance", Hero, Hero), ("udyr_turtlestance_buf", Hero, Hero), ("TurtleStance", Hero, Hero)], ["TurtleStance_buf"]),
        ("Viktor", 3, 2, false, [("viktor_skn3_beamorigin", Hero, Hero)], ["viktor_skn3_beamoriginaugmented"]),
        ("Viktor", 0, 2, false, [], ["viktor_skn3_beamorigin"]),
        ("Volibear", 0, 0, true, [("volibear_q_attack_buf_l", Hero, Hero), ("volibear_q_attack_buf_r", Hero, Hero)], []),
        ("Zyra", 0, 1, false, [("zyra_seed_indicator_sound", "seed", "seed")], ["zyra_seed_indicator_hellvine_nosound"]),
        ("Zyra", 1, 1, false, [("zyra_seed_indicator_hellvine_nosound", "seed", "seed")], ["zyra_seed_indicator_sound"]),
    ];

    [Check("scripting.effects-312-carry-the-names-and-anchors-of-the-replays")]
    public static void CastsDrawTheEffectsOf312()
    {
        var failures = new List<string>();
        foreach (var row in Casts)
        {
            var label = $"{row.Champion} skin {row.Skin} slot {row.Slot}";
            using var match = Arena(row.Champion, row.Skin);
            if (!(row.OnHero ? match.Cast(row.Slot) : match.Cast(row.Slot, match.Foe))) { failures.Add($"{label}: not cast"); continue; }
            match.Advance(1.6);
            foreach (var (name, bind, target) in row.Expected)
            {
                var drawn = match.Log.EffectCalls.Where(call => Named(call.Name, name)).ToList();
                if (!drawn.Any(call => bind == "seed" ? call.Bind != 0 && call.Bind == call.Target : call.Bind == Id(match, bind) && call.Target == Id(match, target)))
                    failures.Add($"{label}: {name}, got {string.Join(" / ", drawn.Select(call => $"bind {call.Bind:x} target {call.Target:x}"))}");
            }
            failures.AddRange(row.Absent.Where(name => match.Log.EffectCalls.Any(call => Named(call.Name, name))).Select(name => $"{label}: {name} is drawn"));
            if (match.Module.ScriptFailures.Count != 0) failures.Add($"{label}: {string.Join(" | ", match.Module.ScriptFailures.Select(failure => failure.Message))}");
        }
        TestAssert.True(failures.Count == 0, string.Join("\n", failures));
    }

    [Check("scripting.effects-312-attacks-draw-their-burst-on-the-unit-hit")]
    public static void AttacksDrawTheirBurst()
    {
        foreach (var (champion, name) in new[] { ("Viktor", "viktorbasicattack_tar"), ("Graves", "graves_base_ba_tar") })
        {
            using var match = Arena(champion, 0);
            match.Hero.AttackTarget = match.Foe.NetId;
            match.Advance(3.0);
            var bursts = match.Log.EffectCalls.Where(call => Named(call.Name, name)).ToList();
            TestAssert.True(bursts.Count >= 2, $"{champion}: a burst for each attack, got {bursts.Count}");
            // Graves's burst names no target object (1 238 of 1 238 in the 3.11 to 3.13 replays).
            var target = champion == "Graves" ? 0u : match.Foe.NetId;
            TestAssert.True(bursts.All(call => call.Bind == match.Foe.NetId && call.Target == target), $"{champion}: on the unit hit");
        }
    }

    [Check("scripting.effects-312-one-crystal-on-each-block-of-the-wall")]
    public static void EachBlockOfTheWallHasItsCrystal()
    {
        using var match = Arena("Anivia", 0);
        TestAssert.True(match.Cast(1, match.Foe), "Crystallize casts");
        match.Advance(0.6);
        var crystals = match.Log.EffectCalls.Where(call => Named(call.Name, "cryo_crystalize")).ToList();
        TestAssert.Equal(4, crystals.Count, "four blocks at rank 1");
        TestAssert.Equal(4, crystals.Select(call => call.Bind).Distinct().Count(), "each on its own block");
        TestAssert.True(crystals.All(call => call.Target == 0 && call.Direction is { X: > 0.9f }), "turned to the far side, no target");
    }

    private static bool Named(string call, string name) => string.Equals(call, name + ".troy", StringComparison.OrdinalIgnoreCase);

    private static uint Id(Match match, string who) => who switch { Hero => match.Hero.NetId, Foe => match.Foe.NetId, _ => 0u };

    private static Match Arena(string champion, int skin)
    {
        var match = new Match(champion, foeChampion: "Sivir");
        match.Hero.SkinId = skin;
        match.Hero.Position = new Position2(7000, 7000);
        match.Foe.Position = new Position2(7350, 7000);
        for (var slot = 0; slot < 4; slot++) match.Hero.SpellRanks[slot] = 1;
        match.Refill();
        match.Advance(0.3);
        return match;
    }
}

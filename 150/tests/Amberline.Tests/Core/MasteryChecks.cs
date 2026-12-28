using System;
using System.Collections.Generic;
using System.Linq;
using Amberline.Core;
using Amberline.Data;

namespace Amberline.Tests.Core;

/// <summary>
/// The 3.12 mastery pages the checks use as input (ids 511-762). Each full page spends 30 points 21/9, legal under the 3.12
/// TalentTree.xml rules (row thresholds 0/4/8/12/16/20, prerequisites at their MaxRank), and takes the summoner talent of its trees.
/// </summary>
public static class MasteryTestPages
{
    // Utility 9: Summoner's Insight, Meditation 3, Expanded Mind 3, Mastermind 1, Greed 1.
    private static readonly Dictionary<int, int> UtilityNine = new() { [711] = 1, [713] = 3, [723] = 3, [722] = 1, [731] = 1 };
    // Defense 9: Summoner's Resolve, Durability 4, Hardiness 3, Veteran's Scars.
    private static readonly Dictionary<int, int> DefenseNine = new() { [611] = 1, [613] = 4, [621] = 3, [633] = 1 };

    /// <summary>
    /// 21/0/9 Offense: Summoner's Wrath, Sorcery 1, Butcher 2, Blast 4, Havoc 3, Arcane Knowledge, Brute Force 1, Mental Force 3,
    /// Archmage 4, Executioner; plus the utility nine.
    /// </summary>
    public static MasteryPage Offense(MasteryCatalog catalog) => Page(catalog, new Dictionary<int, int>
    {
        [511] = 1, [513] = 1, [514] = 2, [523] = 4, [531] = 3, [533] = 1, [542] = 1, [543] = 3, [553] = 4, [562] = 1,
    }, UtilityNine);

    /// <summary>
    /// 0/21/9 Defense: Summoner's Resolve, Durability 4, Tough Skin 2, Hardiness 3, Unyielding 2, Veteran's Scars, Juggernaut 3,
    /// Legendary Armor 3, Good Hands, Honor Guard; plus the utility nine.
    /// </summary>
    public static MasteryPage Defense(MasteryCatalog catalog) => Page(catalog, new Dictionary<int, int>
    {
        [611] = 1, [613] = 4, [614] = 2, [621] = 3, [631] = 2, [633] = 1, [643] = 3, [652] = 3, [653] = 1, [662] = 1,
    }, UtilityNine);

    /// <summary>
    /// 0/9/21 Utility: Summoner's Insight, Meditation 3, Mastermind 3, Scout, Greed 3, Runic Affinity, Strength of Spirit 3,
    /// Awareness 1, Intelligence 3, Pickpocket, Nimble; plus the defense nine.
    /// </summary>
    public static MasteryPage Utility(MasteryCatalog catalog) => Page(catalog, new Dictionary<int, int>
    {
        [711] = 1, [713] = 3, [722] = 3, [721] = 1, [731] = 3, [732] = 1, [743] = 3, [742] = 1, [752] = 3, [751] = 1, [762] = 1,
    }, DefenseNine);

    /// <summary>One talent at the given rank (a first-row talent is legal alone): 511, 611 and 711 hold the summoner flags.</summary>
    public static MasteryPage Single(MasteryCatalog catalog, int id, int rank = 1) =>
        MasteryPage.Create(catalog, new Dictionary<int, int> { [id] = rank });

    private static MasteryPage Page(MasteryCatalog catalog, Dictionary<int, int> main, Dictionary<int, int> rest) =>
        MasteryPage.Create(catalog, main.Concat(rest).ToDictionary(pair => pair.Key, pair => pair.Value));
}

public static class MasteryChecks
{
    [Check("data.masteries.catalog")]
    public static void CatalogReadsShippedTree()
    {
        var catalog = new MasteryCatalog();
        TestAssert.Equal(56, catalog.Definitions.Count);
        TestAssert.Equal(
            new[] { 511, 512, 513, 514, 522, 523, 524, 531, 532, 533, 541, 542, 543, 544, 551, 552, 553, 562,
                611, 612, 613, 614, 621, 622, 624, 631, 632, 633, 634, 641, 642, 643, 651, 652, 653, 654, 662,
                711, 712, 713, 714, 721, 722, 723, 724, 731, 732, 733, 734, 741, 742, 743, 744, 751, 752, 762 },
            catalog.Definitions.Select(definition => definition.Id).ToArray());
        TestAssert.Equal(18, catalog.Definitions.Count(definition => definition.GroupId == 1));
        TestAssert.Equal(19, catalog.Definitions.Count(definition => definition.GroupId == 2));
        TestAssert.Equal(19, catalog.Definitions.Count(definition => definition.GroupId == 3));

        var sorcery = catalog.Get(513);
        TestAssert.Equal("Sorcery", sorcery.DisplayName);
        TestAssert.Equal(1, sorcery.GroupId);
        TestAssert.Equal(1, sorcery.Row);
        TestAssert.Equal(4, sorcery.MaxRank);
        TestAssert.Equal(4, sorcery.LevelDescriptions.Count);

        var arcaneKnowledge = catalog.Get(533);
        TestAssert.Equal(523, arcaneKnowledge.PrerequisiteId);
        TestAssert.Equal(3, arcaneKnowledge.Row);
        TestAssert.True(arcaneKnowledge.LevelDescriptions[0].Contains("8%", StringComparison.Ordinal));
        TestAssert.True(catalog.TryGet(762, out var nimble), "the utility capstone must be present");
        TestAssert.Equal("Nimble", nimble!.DisplayName);
        TestAssert.Equal(3, nimble.GroupId);
        TestAssert.Equal("Summoner's Wrath", catalog.Get(511).DisplayName);
        TestAssert.Equal("Strength of Spirit", catalog.Get(743).DisplayName);
        TestAssert.True(catalog.TryGet(211, out _) == false, "the 1.0.0.132 ids are gone from the 3.12 tree");
        TestAssert.Equal(3, catalog.Get(531).MaxRank, "Havoc has three ranks");
        TestAssert.Equal(2, catalog.Get(514).MaxRank);
        // Batch 770: the catalog's error names no patch any more.
        try
        {
            catalog.Get(211);
            TestAssert.True(false, "an unknown id must throw");
        }
        catch (KeyNotFoundException error)
        {
            TestAssert.False(error.Message.Contains("patch-126", StringComparison.Ordinal), error.Message);
        }
    }

    [Check("core-masteries.page-validation")]
    public static void PageRejectsInvalidAllocationsAndAcceptsEmpty()
    {
        var catalog = new MasteryCatalog();
        var empty = MasteryPage.Create(catalog);
        TestAssert.Equal(0, empty.TotalPoints);
        TestAssert.Equal(0, empty.Allocations.Count);

        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [999] = 1 }));
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [513] = -1 }));
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [513] = 5 }));
        // 31 points: a full page plus one.
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            MasteryTestPages.Offense(catalog).Allocations.Append(new KeyValuePair<int, int>(612, 1))
                .ToDictionary(pair => pair.Key, pair => pair.Value)));

        // Row 2 opens at 4 earlier points; Arcane Knowledge needs Blast at its MaxRank.
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [523] = 1 }));
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [513] = 4, [514] = 2, [512] = 2, [522] = 4, [533] = 1 }));

        var valid = MasteryPage.Create(catalog,
            new Dictionary<int, int> { [513] = 4, [523] = 4, [533] = 1 });
        TestAssert.Equal(9, valid.TotalPoints);
        TestAssert.Equal(1, valid.Rank(533));
        TestAssert.Equal(0, valid.Rank(512));
        TestAssert.True(MasteryPage.TryCreate(catalog, valid.Allocations, out _, out _));

        var source = new Dictionary<int, int> { [513] = 1 };
        var isolated = MasteryPage.Create(catalog, source);
        source[513] = 3;
        source[523] = 3;
        TestAssert.Equal(1, isolated.Rank(513));
        TestAssert.Equal(0, isolated.Rank(523));

        foreach (var page in new[] { MasteryTestPages.Offense(catalog), MasteryTestPages.Defense(catalog), MasteryTestPages.Utility(catalog) })
            TestAssert.Equal(30, page.TotalPoints, "the test pages spend the whole 30 points");
    }

    [Check("core-masteries.prerequisite-ranks")]
    public static void PageRequiresFullPrerequisiteRanks()
    {
        var catalog = new MasteryCatalog();

        // Arcane Knowledge (533) needs Blast (523) at 4.
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [513] = 4, [514] = 2, [523] = 3, [533] = 1 }));
        var arcane = MasteryPage.Create(catalog, new Dictionary<int, int> { [513] = 4, [523] = 4, [533] = 1 });
        TestAssert.Equal(1, arcane.Rank(533));

        // Weapon Expertise (532) needs Deadliness (522) at 4.
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [512] = 4, [511] = 1, [522] = 3, [532] = 1 }));
        var expertise = MasteryPage.Create(catalog, new Dictionary<int, int> { [512] = 4, [522] = 4, [532] = 1 });
        TestAssert.Equal(1, expertise.Rank(532));

        // Veteran's Scars (633) needs Durability (613) at 4.
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [611] = 1, [613] = 3, [614] = 1, [621] = 3, [633] = 1 }));
        var scars = MasteryPage.Create(catalog, new Dictionary<int, int> { [611] = 1, [613] = 4, [621] = 3, [633] = 1 });
        TestAssert.Equal(1, scars.Rank(633));

        // Bladed Armor (624) needs Tough Skin (614) at 2.
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [613] = 4, [614] = 1, [624] = 1 }));
        var bladed = MasteryPage.Create(catalog, new Dictionary<int, int> { [613] = 2, [614] = 2, [624] = 1 });
        TestAssert.Equal(1, bladed.Rank(624));
    }

    [Check("core-masteries.summoner-level-validation")]
    public static void PageValidatesSummonerLevelSeparately()
    {
        var catalog = new MasteryCatalog();
        TestAssert.Throws<ArgumentOutOfRangeException>(() => MasteryPage.Create(catalog, summonerLevel: 0));
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog,
            new Dictionary<int, int> { [513] = 2 }, summonerLevel: 1));
        TestAssert.True(MasteryPage.TryCreate(catalog, null, out var empty, out var error, summonerLevel: 1));
        TestAssert.Equal(0, empty.TotalPoints);
        TestAssert.True(error is null);
    }

    [Check("core-masteries.effects-zero")]
    public static void EffectsKeepEmptyPageCompatible()
    {
        var effects = MasteryEffects.Calculate(MasteryPage.Empty, championLevel: 18);
        TestAssert.True(effects.IsEmpty);
        TestAssert.Equal(0, effects.Modifiers.Count);
        TestAssert.Equal(1.0, effects.Combat.NonTrueDamageDealtMultiplier);
        TestAssert.Equal(1.0, effects.Combat.NonTrueDamageTakenMultiplier);
        TestAssert.Equal(0.0, effects.Summoner.DefensiveMastery);
        TestAssert.Equal(0.0, effects.Economy.ExperiencePercentBonus);
    }

    /// <summary>The 21/0/9 offense page at champion level 18, every number the client text's own.</summary>
    [Check("core-masteries.effects-stat-formulas")]
    public static void EffectsUseShippedStatFormulas()
    {
        var effects = MasteryEffects.Calculate(MasteryTestPages.Offense(new MasteryCatalog()), championLevel: 18);

        TestAssert.Near(1.5, effects.Modifiers["FlatPhysicalDamageMod"], 1e-12, "Brute Force 1");
        TestAssert.Near(-0.01, effects.Modifiers["PercentCooldownMod"], 1e-12, "Sorcery 1");
        TestAssert.Near(0.08, effects.Modifiers["PercentMagicPenetrationMod"], 1e-12, "Arcane Knowledge");
        TestAssert.Near(18.0 + 6.0, effects.Modifiers["FlatMagicDamageMod"], 1e-12, "Blast 4 (1 AP per level) and Mental Force 3");
        TestAssert.Near(10.0 * 18, effects.Modifiers["FlatMPPoolMod"], 1e-12, "Expanded Mind 3: 10 mana per level");
        TestAssert.False(effects.Modifiers.ContainsKey("FlatEnergyPoolMod"), "Expanded Mind gives no energy in 3.12");
        TestAssert.Near(0.6, effects.Modifiers["FlatMPRegenMod"], 1e-12, "Meditation 3: 3 mana per 5 s");
        TestAssert.Near(0.5, effects.Economy.GoldPer10Bonus, 1e-12, "Greed 1");
        TestAssert.Near(1.02, effects.Combat.NonTrueDamageDealtMultiplier, 1e-12, "Havoc 3");
        TestAssert.Near(0.05, effects.Combat.ArchmageAbilityPowerPercent, 1e-12, "Archmage 4");
        TestAssert.Equal(25000.0, effects.Combat.ArchmageDurationSeconds);
        TestAssert.Near(4.0, effects.Combat.ButcherMinionDamageBonus, 1e-12, "Butcher 2");
        TestAssert.Near(0.04, effects.Summoner.SummonerCooldownBonus, 1e-12, "Mastermind 1");
        TestAssert.Equal(1.0, effects.Summoner.OffensiveMastery);
        TestAssert.Equal(1.0, effects.Summoner.UtilityMastery);
        TestAssert.Equal(0.0, effects.Summoner.DefensiveMastery);
    }

    /// <summary>The 0/21/9 defense page at champion levels 1 and 18, and the 0/9/21 utility page's Strength of Spirit.</summary>
    [Check("core-masteries.effects-combat-hooks")]
    public static void EffectsExposeCombatHooksWithoutApplyingThem()
    {
        var catalog = new MasteryCatalog();
        var effects = MasteryEffects.Calculate(MasteryTestPages.Defense(catalog));

        TestAssert.Near(5.0, effects.Modifiers["FlatArmorMod"], 1e-12, "Hardiness 3");
        TestAssert.Near(30.0 + 6.0, effects.Modifiers["FlatHPPoolMod"], 1e-12, "Veteran's Scars 30 + Durability 4 at level 1 (6)");
        TestAssert.Near(0.04, effects.Modifiers["PercentHPPoolMod"], 1e-12, "Juggernaut 3");
        TestAssert.Near(2.0, effects.Combat.UnyieldingDamageBlock, 1e-12, "Unyielding 2");
        TestAssert.Near(2.0, effects.Combat.MonsterDamageBlock, 1e-12, "Tough Skin 2");
        TestAssert.Near(0.97, effects.Combat.NonTrueDamageTakenMultiplier, 1e-12, "Honor Guard");
        TestAssert.Near(0.05, effects.Combat.BonusResistancePercent, 1e-12, "Legendary Armor 3");
        TestAssert.Near(0.10, effects.Economy.RespawnTimePercent, 1e-12, "Good Hands");
        TestAssert.Equal(1.0, effects.Summoner.DefensiveMastery);
        TestAssert.Near(0.0, effects.Combat.StrengthOfSpiritHealthRegenPerMaxMana, 1e-12);
        TestAssert.False(effects.Modifiers.ContainsKey("FlatHPRegenMod"), "no flat regen row on the defense page");
        // Durability scales with the champion level.
        TestAssert.Near(30.0 + 6.0 * 18, MasteryEffects.Calculate(MasteryTestPages.Defense(catalog), 18).Modifiers["FlatHPPoolMod"], 1e-12);

        var utility = MasteryEffects.Calculate(MasteryTestPages.Utility(catalog));
        TestAssert.Near(0.0015, utility.Combat.StrengthOfSpiritHealthRegenPerMaxMana, 1e-12,
            "Strength of Spirit 3: 3 health per 5 s for 400 maximum mana, per point of mana per second");
        TestAssert.False(utility.Modifiers.ContainsKey("FlatHPRegenMod"),
            "Strength of Spirit's per-mana factor is not a flat regen row");
    }

    /// <summary>
    /// Batch 551: a mastery's <c>IncFlatDodgeMod</c> composed with a script buff's dodge as remaining chance. Batch 770: the
    /// 3.12 tree has no dodge talent, so a full page adds
    /// nothing and the buff's dodge passes through alone.
    /// </summary>
    [Check("core-masteries.evasion-composes-with-script-dodge")]
    public static void EvasionComposesWithScriptDodge()
    {
        var catalog = new MasteryCatalog();
        var noItems = new Amberline.Simulation.InventorySlot?[] { null, null, null, null, null, null };
        var buff = new Amberline.Core.Buffs.BuffState("dodge-source",
            new Amberline.Core.Buffs.BuffPayload { Dodge = 0.20 }, expiresAt: 100.0);
        double Dodge(MasteryPage page, bool withBuff) => Amberline.Simulation.Stats.HeroStatCalculator.Calculate(
            GameData.Default, new ItemCatalog(GameData.Default.Paths),
            new Amberline.Simulation.Stats.HeroStatsInput("Annie", 6, noItems,
                withBuff ? [buff] : null, masteries: page)).Dodge;
        foreach (var page in new[] { MasteryTestPages.Offense(catalog), MasteryTestPages.Defense(catalog), MasteryTestPages.Utility(catalog) })
        {
            TestAssert.False(MasteryEffects.Calculate(page, 6).Modifiers.ContainsKey("FlatDodgeMod"), "no 3.12 talent writes dodge");
            TestAssert.Near(0.0, Dodge(page, withBuff: false), 1e-12, "the page alone");
            TestAssert.Near(0.20, Dodge(page, withBuff: true), 1e-12, "the buff alone");
        }
    }

    /// <summary>
    /// Batch 770: the stock 1.0.0.126 AIR client sends (and accounts store) its own tree's ids, which the 3.12 tree does not
    /// hold. The roster drops them with one stderr line per page and seats the rest, instead of stopping the match at
    /// "Unknown mastery id 106" (NOT RETAIL: retail's client and server shared one tree). A known page passes untouched.
    /// </summary>
    [Check("server.roster-skips-unknown-mastery-ids", Serial = true)]
    public static void RosterSkipsUnknownMasteryIdsWithOneLine()
    {
        var catalog = new MasteryCatalog();
        var known = new Dictionary<int, int> { [513] = 4, [523] = 4, [533] = 1 };
        TestAssert.True(ReferenceEquals(known, MasteryPage.KnownOnly(catalog, known, out var none)) && none.Count == 0,
            "a page of the data's own tree passes as it is");

        // Annie's 126 Easy bot page, as the 126 AIR client would send it, plus one 3.12 id.
        var page126 = new Dictionary<int, int> { [102] = 4, [103] = 1, [106] = 3, [107] = 1, [512] = 1 };
        var previous = Console.Error;
        var error = new System.IO.StringWriter();
        Console.SetError(error);
        try
        {
            var loadout = Amberline.Server.MatchRoster.ValidateLoadout(
                new Amberline.Server.MatchPlayer("Air126", "Annie", Team.Order, Masteries: page126));
            TestAssert.Equal(1, loadout.Masteries.TotalPoints, "only the known id is seated");
            TestAssert.Equal(1, loadout.Masteries.Rank(512));
            var lines = error.ToString().Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
            TestAssert.Equal(1, lines.Length, "one line per page: " + error);
            TestAssert.True(lines[0].Contains("Air126", StringComparison.Ordinal) &&
                            lines[0].Contains("102, 103, 106, 107", StringComparison.Ordinal), lines[0]);
            // The production roster path (the platform's launch) seats the page instead of throwing.
            var seats = Amberline.Server.MatchRoster.ToParticipants([
                new Amberline.Server.MatchPlayer("Air126", "Annie", Team.Order, Masteries: page126),
            ]);
            TestAssert.Equal(1, seats[0].Masteries!.TotalPoints);
        }
        finally
        {
            Console.SetError(previous);
        }
        // An id this tree does not hold is still refused when a caller validates the page itself (the launcher's editor).
        TestAssert.Throws<ArgumentException>(() => MasteryPage.Create(catalog, page126));
    }

    /// <summary>
    /// Batch 770: the headless match seats its bots from the shipped <c>&lt;X&gt;BotMasteries.inibin</c>, which 1.0.0.132 ships
    /// byte for byte from 1.0.0.126 (ids its tree no longer holds). Batch 768 saw such a match stop at "Unknown mastery id 106";
    /// the reader now seats a legal page of the data's tree with the shipped points per tree, and the match starts.
    /// </summary>
    [Check("data.masteries.bot-pages-are-the-clients-own")]
    public static void BotMasteryPagesAreTheClientsOwn()
    {
        var paths = GameData.Default.Paths;
        var catalog = new MasteryCatalog(paths);
        var dropped = new List<string>();
        var seen = 0;
        foreach (var file in System.IO.Directory.EnumerateFiles(paths.Data("Characters"), "*BotMasteries.inibin", System.IO.SearchOption.AllDirectories))
        {
            var champion = System.IO.Path.GetFileName(file)[..^"BotMasteries.inibin".Length];
            for (var difficulty = 0; difficulty < BotLoadoutReader.Difficulties.Count; difficulty++)
            {
                if (BotLoadoutReader.Read(paths, champion, difficulty) is not { } data) continue;
                TestAssert.True(MasteryPage.TryCreate(catalog, data.Masteries, out var page, out var why), $"{champion} {difficulty}: {why}");
                if (page.TotalPoints > 0) seen++;
                else if (difficulty == 3 && ChampionCatalog.PlayableNames.Contains(champion)) dropped.Add(champion);
            }
        }
        TestAssert.True(seen > 0, "the client ships bot pages on its own tree");
        TestAssert.Equal("", string.Join(", ", dropped),
            "no bot the client equips has a page on an earlier tree");
    }

    [Check("tools.headless-match-starts-with-132-bot-mastery-pages", Serial = true, TimeoutSeconds = 600)]
    public static void HeadlessMatchStartsWithBotMasteryPagesOfTheDataTree()
    {
        var root = System.IO.Path.Combine(System.IO.Path.GetTempPath(), "league-b770-masteries-" + Guid.NewGuid().ToString("N"));
        var pages = new List<(string Champion, MasteryPage Page)>();
        try
        {
            // A 3v3 (the smallest ordinary roster) of bot champions, those that ship Bot*Masteries.inibin first.
            var supported = ChampionCatalog.PlayableNames.Where(Amberline.Simulation.Bots.BotController.SupportedChampions.Contains).ToArray();
            var withPages = supported.Where(name => BotLoadoutReader.Read(GameData.Default.Paths, name, 3) is { Masteries.Count: > 0 }).ToArray();
            TestAssert.True(withPages.Length > 0, "at least one playable bot champion ships a mastery section");
            var roster = withPages.Concat(supported.Except(withPages)).Take(6).ToArray();
            var report = Amberline.Tools.Diagnostics.HeadlessMatch.Run(new Amberline.Tools.Diagnostics.HeadlessMatchOptions(770, root, 1.0,
                roster)
            {
                OnStep = runtime =>
                {
                    if (!runtime.Session.Started || pages.Count > 0) return;
                    pages.AddRange(runtime.Session.Participants.Select(seat => (seat.ChampionName, seat.Hero?.Masteries ?? seat.Masteries)));
                },
                StopWhen = () => pages.Count > 0,
            });
            TestAssert.Equal("stopped", report.Outcome, report.Summary());
            var catalog = new MasteryCatalog();
            TestAssert.Equal(6, pages.Count, "every seat was created");
            foreach (var (champion, page) in pages.Where(seat => withPages.Contains(seat.Champion)))
            {
                TestAssert.Equal(30, page.TotalPoints, champion + ": the Hard section's 30 points");
                TestAssert.True(page.Allocations.Keys.All(id => catalog.TryGet(id, out _)), champion + ": every id is in the data's tree");
                TestAssert.True(MasteryPage.TryCreate(catalog, page.Allocations, out _, out var why), champion + ": " + why);
            }
        }
        finally
        {
            try { System.IO.Directory.Delete(root, recursive: true); } catch (Exception) { /* temp output only */ }
        }
    }

    /// <summary>The 0/9/21 utility page: the economy fields and the summoner flags.</summary>
    [Check("core-masteries.effects-summoner-economy")]
    public static void EffectsExposeSummonerAndEconomyValues()
    {
        var catalog = new MasteryCatalog();
        var effects = MasteryEffects.Calculate(MasteryTestPages.Utility(catalog));

        TestAssert.Near(0.0125, effects.Economy.ExperiencePercentBonus, 1e-12, "Awareness 1");
        TestAssert.Equal(1.5, effects.Economy.GoldPer10Bonus, "Greed 3");
        TestAssert.Near(0.03, effects.Modifiers["PercentMovementSpeedMod"], 1e-12, "Nimble");
        TestAssert.Near(-0.06, effects.Modifiers["PercentCooldownMod"], 1e-12, "Intelligence 3");
        TestAssert.Near(5.0, effects.Modifiers["FlatArmorMod"], 1e-12, "Hardiness 3");
        TestAssert.Near(0.10, effects.Summoner.SummonerCooldownBonus, 1e-12, "Mastermind 3");
        TestAssert.Equal(1.0, effects.Summoner.UtilityMastery);
        TestAssert.Equal(1.0, effects.Summoner.DefensiveMastery);
        TestAssert.Equal(0.0, effects.Summoner.OffensiveMastery);
        TestAssert.Near(0.20, effects.Combat.NeutralBuffDurationPercent, 1e-12, "Runic Affinity");
        TestAssert.True(effects.Combat.MonsterBuffs);
        TestAssert.False(effects.Combat.MonsterBuffs2, "no 3.12 talent adds MonsterBuffs2");
        TestAssert.Equal(0, effects.Economy.StartingItem, "no Biscuiteer on the page");

        // Biscuiteer (734) and Explorer (744): what the champion holds when the game starts.
        var start = MasteryEffects.Calculate(MasteryPage.Create(catalog, new Dictionary<int, int>
        {
            [711] = 1, [713] = 3, [722] = 3, [721] = 1, [731] = 3, [734] = 1, [744] = 1,
        })).Economy;
        TestAssert.Equal(2009, start.StartingItem, "Total Biscuit of Rejuvenation");
        TestAssert.Equal(2052, start.StartingSnack, "Poro-Snax, Howling Abyss only");
        TestAssert.Equal(2050, start.StartingWard, "Explorer's Ward");
        TestAssert.Equal(25.0, start.StartingWardGold, "Explorer on the other maps");
    }
}

using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using Amberline.Core;
using Amberline.Data;
using Amberline.Scripting.BuildingBlocks;

namespace Amberline.Tests.Core;

/// <summary>
/// The differential oracle of the mastery conversion. <see cref="MasteryEffects.Calculate"/> reads every number from the
/// <c>Talents/&lt;id&gt;</c> scripts (scripts/Talents: the 3.12 release ships them without code); this file holds an independent table,
/// the 3.12 tooltips, and compares the two on the pages the mastery checks pin.
/// </summary>
public static class MasteryEffectsDifferentialChecks
{
    /// <summary>
    /// The 3.12 tooltip numbers, written as the stat rows the calculator keys them by. They are not production code and
    /// nothing else may read them. A per-5-seconds tooltip is the per-second row divided by 5.
    /// </summary>
    public static class Tooltips
    {
        public static MasteryContribution Calculate(MasteryPage page, int championLevel = 1)
        {
            if (page.TotalPoints == 0) return MasteryContribution.Empty;

            var modifiers = new Dictionary<string, double>(StringComparer.Ordinal);
            var rank = page.Rank;
            double Of(int id, params double[] byRank) => rank(id) == 0 ? 0.0 : byRank[rank(id) - 1];

            Add(modifiers, "PercentAttackSpeedMod", rank(512) * 0.01);                  // Fury +1..4%
            Add(modifiers, "PercentCooldownMod", rank(513) * -0.01);                    // Sorcery 1..4%
            Add(modifiers, "FlatPhysicalDamageMod", rank(522) * 3.0 / 18 * championLevel); // Deadliness 3..12 AD at level 18
            Add(modifiers, "FlatMagicDamageMod", rank(523) * 0.25 * championLevel);     // Blast 0.25..1 AP per level
            Add(modifiers, "PercentArmorPenetrationMod", Of(532, 0.08));               // Weapon Expertise 8%
            Add(modifiers, "PercentMagicPenetrationMod", Of(533, 0.08));               // Arcane Knowledge 8%
            Add(modifiers, "FlatPhysicalDamageMod", rank(542) * 1.5);                   // Brute Force 1.5/3
            Add(modifiers, "FlatMagicDamageMod", rank(543) * 2.0);                      // Mental Force 2/4/6
            Add(modifiers, "FlatArmorPenetrationMod", Of(552, 2.0, 3.5, 5.0));         // Sunder
            Add(modifiers, "FlatHPPoolMod", rank(613) * 1.5 * championLevel);           // Durability 1.5..6 per level
            Add(modifiers, "FlatArmorMod", Of(621, 2.0, 3.5, 5.0));                    // Hardiness
            Add(modifiers, "FlatSpellBlockMod", Of(622, 2.0, 3.5, 5.0));               // Resistance
            Add(modifiers, "FlatHPPoolMod", Of(633, 30.0));                            // Veteran's Scars +30
            Add(modifiers, "PercentHPPoolMod", Of(643, 0.015, 0.0275, 0.04));          // Juggernaut
            Add(modifiers, "FlatMPRegenMod", rank(713) / 5.0);                          // Meditation 1/2/3 per 5 s
            Add(modifiers, "FlatMPPoolMod", Of(723, 4.0, 7.0, 10.0) * championLevel);   // Expanded Mind 4/7/10 mana per level
            Add(modifiers, "PercentLifeStealMod", rank(733) * 0.01);                    // Vampirism 1..3%
            Add(modifiers, "PercentSpellVampMod", rank(733) * 0.01);                    // ... and spell vamp
            Add(modifiers, "PercentCooldownMod", rank(752) * -0.02);                    // Intelligence 2/4/6%
            Add(modifiers, "PercentMovementSpeedMod", Of(762, 0.03));                  // Nimble 3%

            var combat = new MasteryCombatEffects(
                ArchmageAbilityPowerPercent: rank(553) * 0.0125,                          // Archmage 1.25..5% AP
                ArchmageDurationSeconds: rank(553) > 0 ? 25000.0 : 0.0,                   // (the talent's own permanent add)
                StrengthOfSpiritHealthRegenPerMaxMana: rank(743) / 400.0 / 5.0,           // 1/2/3 per 5 s for each 400 mana
                UnyieldingDamageBlock: rank(631),                                         // Unyielding 1/2
                NonTrueDamageDealtMultiplier: Of(531, 0.0067, 0.0133, 0.02) + 1.0,        // Havoc 0.67/1.33/2%
                NonTrueDamageTakenMultiplier: 1.0 - Of(662, 0.03),                        // Honor Guard 3%
                MonsterDamageBlock: rank(614),                                            // Tough Skin 1/2
                SlowResist: rank(632) * 0.075,                                            // Relentless 7.5/15%
                Tenacity: rank(642) * 0.05,                                               // Tenacious 5/10/15%
                BonusResistancePercent: Of(652, 0.02, 0.035, 0.05),                       // Legendary Armor
                NeutralBuffDurationPercent: Of(732, 0.20),                                // Runic Affinity 20%
                MonsterBuffs: rank(732) > 0,
                MonsterBuffs2: false,
                ButcherMinionDamageBonus: rank(514) * 2.0);                               // Butcher 2/4

            var summoner = new MasterySummonerEffects(
                SummonerCooldownBonus: Of(722, 0.04, 0.07, 0.10),                        // Mastermind 4/7/10%
                OffensiveMastery: rank(511),
                DefensiveMastery: rank(611),
                UtilityMastery: rank(711));

            var economy = new MasteryEconomyEffects(
                ExperiencePercentBonus: rank(742) * 0.0125,                               // Awareness 1.25..5%
                GoldPer10Bonus: rank(731) * 0.5,                                          // Greed 0.5..2 per 10 s
                RespawnTimePercent: Of(653, 0.10),                                       // Good Hands 10%
                StartingItem: rank(734) > 0 ? 2009 : 0,                                   // Biscuiteer
                StartingWard: rank(744) > 0 ? 2050 : 0,                                   // Explorer
                StartingWardGold: Of(744, 25.0),
                StartingSnack: rank(734) > 0 ? 2052 : 0);                                // Biscuiteer, Howling Abyss

            return new MasteryContribution(
                new ReadOnlyDictionary<string, double>(modifiers), combat, summoner, economy);
        }

        private static void Add(IDictionary<string, double> modifiers, string name, double value)
        {
            if (value == 0.0) return;
            modifiers[name] = modifiers.TryGetValue(name, out var previous) ? previous + value : value;
        }
    }

    [Check("core-masteries.effects-summoner-avatar-vars")]
    public static void SummonerFieldsAreTheFeedersAvatarVars()
    {
        // The summoner fields are the AvatarVars the feeder scripts write in SetVarsByLevel, beside the flags and amounts the other
        // talents write there for APBonusDamageToTowers, the ward scripts and the stat calculator to read. Pin the writes key by key.
        var catalog = new MasteryCatalog();
        var all = BbLoadoutReport.Talents(new Dictionary<int, int> { [511] = 1, [611] = 1, [711] = 1, [722] = 3 }, 1);

        TestAssert.Near(1.0, all[511].Avatar("offensiveMastery"), 1e-12, "511");
        TestAssert.Near(1.0, all[611].Avatar("defensiveMastery"), 1e-12, "611");
        TestAssert.Near(1.0, all[711].Avatar("utilityMastery"), 1e-12, "711");
        TestAssert.Near(0.10, all[722].Avatar("SummonerCooldownBonus"), 1e-12, "722");
        foreach (var (id, rank, flag, amount, value) in new[]
                 {
                     (514, 2, "MasteryButcher", "MasteryButcherAmt", 4.0), (624, 1, "MasteryBladedArmor", "MasteryBladedArmorAmt", 6.0),
                     (541, 2, "", "MasteryLethalityAmt", 0.05), (544, 1, "", "MasterySpellswordAmt", 0.05), (551, 1, "MasteryFrenzy", "", 0.0),
                     (612, 3, "", "MasteryPerseveranceAmt", 6.0), (632, 2, "", "MasteryRelentlessAmt", 0.15),
                     (642, 3, "", "MasteryTenaciousAmt", 0.15), (651, 1, "", "MasteryDefenderAmt", 1.0),
                     (652, 3, "", "MasteryLegendaryArmorAmt", 0.05), (712, 3, "", "MasteryWandererAmt", 0.02), (721, 1, "Scout", "", 0.0),
                     (751, 1, "MasteryPickpocket", "", 0.0),
                 })
        {
            // The flags are Lua booleans, which Avatar (a number reader) answers 0: read the owner's table itself.
            var owner = new BbLoadoutOwner();
            var report = BbLoadoutReport.BindTalent(owner, id, rank, 1);
            TestAssert.True(report is not null, "talent " + id + " binds");
            if (flag.Length > 0) TestAssert.True(Equals(owner.AvatarVars[flag], true), id + " writes AvatarVars." + flag);
            if (amount.Length > 0) TestAssert.Near(value, report!.Avatar(amount), 1e-12, id + " writes AvatarVars." + amount);
        }

        // The three flags are MaxRank 1, so the summoner scripts' CO_EQUAL 1 tests read exactly their one legal rank.
        foreach (var id in new[] { 511, 611, 711 })
        {
            TestAssert.True(catalog.TryGet(id, out var definition), "catalog knows talent " + id);
            TestAssert.Equal(1, definition!.MaxRank, "talent " + id + " must stay MaxRank 1");
        }
        // Each probe owns its own loadout: one feeder's report never sees another's writes.
        TestAssert.Near(0.0, all[511].Avatar("defensiveMastery"), 1e-12);
    }

    [Check("core-masteries.effects-script-matches-hand-written")]
    public static void ScriptsAgreeWithTheHandWrittenTables()
    {
        var catalog = new MasteryCatalog();
        foreach (var (name, page) in new[]
                 {
                     ("empty", MasteryPage.Empty),
                     ("offense", MasteryTestPages.Offense(catalog)),
                     ("defense", MasteryTestPages.Defense(catalog)),
                     ("utility", MasteryTestPages.Utility(catalog)),
                     // 21/9/0 AD carry: every attack talent of the offense tree.
                     ("ad-carry", MasteryPage.Create(catalog, new Dictionary<int, int>
                     {
                         [512] = 4, [522] = 4, [531] = 3, [532] = 1, [541] = 2, [542] = 2, [551] = 1, [552] = 3, [562] = 1,
                         [612] = 3, [614] = 2, [622] = 3, [624] = 1,
                     })),
                     // 9/0/21 caster: Sorcery, Blast, Arcane Knowledge; cooldowns, mana and gold.
                     ("caster", MasteryPage.Create(catalog, new Dictionary<int, int>
                     {
                         [513] = 4, [523] = 4, [533] = 1,
                         [711] = 1, [713] = 3, [723] = 3, [724] = 2, [731] = 4, [741] = 2, [742] = 2, [752] = 3, [762] = 1,
                     })),
                     // 0/21/9 bruiser: the shares the stat calculator applies; Biscuiteer and Vampirism.
                     ("bruiser", MasteryPage.Create(catalog, new Dictionary<int, int>
                     {
                         [612] = 3, [613] = 1, [614] = 2, [622] = 3, [632] = 2, [634] = 1, [642] = 3, [643] = 1, [651] = 1, [652] = 3, [662] = 1,
                         [712] = 3, [714] = 1, [722] = 3, [721] = 1, [734] = 1,
                     })),
                     ("vampirism", MasteryPage.Create(catalog, new Dictionary<int, int>
                     {
                         [711] = 1, [713] = 3, [722] = 3, [721] = 1, [733] = 3, [734] = 1, [744] = 1,
                     })),
                 })
        {
            foreach (var level in new[] { 1, 6, 12, 18 })
            {
                var script = MasteryEffects.Calculate(page, level);
                var tooltip = Tooltips.Calculate(page, level);
                Compare(name + "@" + level, tooltip, script);
            }
        }

        // A mastery script may only ask the probe world for things the conversion understands. Anything else would
        // have been dropped silently and would show up here rather than as a wrong number.
        TestAssert.Equal(0, BbLoadoutReport.IgnoredNatives.Count,
            "mastery scripts called: " + string.Join(", ", BbLoadoutReport.IgnoredNatives));
    }

    private static void Compare(string where, MasteryContribution expected, MasteryContribution actual)
    {
        TestAssert.Equal(expected.Modifiers.Count, actual.Modifiers.Count,
            where + ": modifier keys " + string.Join(",", actual.Modifiers.Keys.Order()));
        foreach (var (key, value) in expected.Modifiers)
        {
            TestAssert.True(actual.Modifiers.TryGetValue(key, out var found), where + ": missing modifier " + key);
            TestAssert.Near(value, found, 1e-12, where + ": modifier " + key);
        }

        Compare(where, expected.Combat, actual.Combat);
        TestAssert.Near(expected.Economy.ExperiencePercentBonus, actual.Economy.ExperiencePercentBonus, 1e-12, where + ": XP");
        TestAssert.Near(expected.Economy.GoldPer10Bonus, actual.Economy.GoldPer10Bonus, 1e-12, where + ": gold");
        TestAssert.Near(expected.Economy.RespawnTimePercent, actual.Economy.RespawnTimePercent, 1e-12, where + ": respawn");
        TestAssert.Equal(expected.Economy.StartingItem, actual.Economy.StartingItem, where + ": starting item");
        TestAssert.Equal(expected.Economy.StartingWard, actual.Economy.StartingWard, where + ": starting ward");
        TestAssert.Equal(expected.Economy.StartingWardGold, actual.Economy.StartingWardGold, where + ": starting gold");
        TestAssert.Equal(expected.Economy.StartingSnack, actual.Economy.StartingSnack, where + ": starting snack");
        TestAssert.Near(expected.Summoner.SummonerCooldownBonus, actual.Summoner.SummonerCooldownBonus, 1e-12, where + ": Mastermind");
        TestAssert.Equal(expected.Summoner with { SummonerCooldownBonus = 0.0 }, actual.Summoner with { SummonerCooldownBonus = 0.0 },
            where + ": summoner");
    }

    private static void Compare(string where, MasteryCombatEffects expected, MasteryCombatEffects actual)
    {
        TestAssert.Near(expected.ArchmageAbilityPowerPercent, actual.ArchmageAbilityPowerPercent, 1e-12, where + ": Archmage");
        TestAssert.Equal(expected.ArchmageDurationSeconds, actual.ArchmageDurationSeconds, where + ": Archmage duration");
        TestAssert.Near(expected.StrengthOfSpiritHealthRegenPerMaxMana, actual.StrengthOfSpiritHealthRegenPerMaxMana,
            1e-12, where + ": Strength of Spirit");
        TestAssert.Near(expected.UnyieldingDamageBlock, actual.UnyieldingDamageBlock, 1e-12, where + ": Unyielding");
        TestAssert.Near(expected.NonTrueDamageDealtMultiplier, actual.NonTrueDamageDealtMultiplier, 1e-12, where + ": Havoc");
        TestAssert.Near(expected.NonTrueDamageTakenMultiplier, actual.NonTrueDamageTakenMultiplier, 1e-12, where + ": Honor Guard");
        TestAssert.Near(expected.MonsterDamageBlock, actual.MonsterDamageBlock, 1e-12, where + ": Tough Skin");
        TestAssert.Near(expected.SlowResist, actual.SlowResist, 1e-12, where + ": Relentless");
        TestAssert.Near(expected.Tenacity, actual.Tenacity, 1e-12, where + ": Tenacious");
        TestAssert.Near(expected.BonusResistancePercent, actual.BonusResistancePercent, 1e-12, where + ": Legendary Armor");
        TestAssert.Near(expected.NeutralBuffDurationPercent, actual.NeutralBuffDurationPercent, 1e-12,
            where + ": neutral buff duration");
        TestAssert.Equal(expected.MonsterBuffs, actual.MonsterBuffs, where + ": MonsterBuffs");
        TestAssert.Equal(expected.MonsterBuffs2, actual.MonsterBuffs2, where + ": MonsterBuffs2");
        TestAssert.Near(expected.ButcherMinionDamageBonus, actual.ButcherMinionDamageBonus, 1e-12, where + ": Butcher");
    }

    [Check("core-masteries.effects-script-damage-probes")]
    public static void DamageHooksLeaveTrueDamageAloneAndKnowTheirOwnShape()
    {
        // The 3.12 damage hooks: 524 Destruction, 531 Havoc and 562 Executioner (CharOnPreDealDamage), 641 Block and 654 Reinforced
        // Armor (CharOnBeingHit), 614 Tough Skin, 631 Unyielding, 634 Safeguard and 662 Honor Guard (CharOnPreDamage), all gated on
        // not-TRUE. A true-damage hit must come back untouched, and each hook's shape must be exact.
        var talents = BbLoadoutReport.Talents(new Dictionary<int, int>
        {
            [524] = 1, [531] = 3, [562] = 1, [614] = 2, [631] = 2, [634] = 1, [641] = 1, [654] = 1, [662] = 1,
        }, 18);
        foreach (var (id, hook) in new[]
                 {
                     (524, "CharOnPreDealDamage"), (531, "CharOnPreDealDamage"), (562, "CharOnPreDealDamage"), (614, "CharOnPreDamage"),
                     (631, "CharOnPreDamage"), (634, "CharOnPreDamage"), (662, "CharOnPreDamage"),
                     (641, "CharOnBeingHit"), (654, "CharOnBeingHit"),
                 })
        {
            var trueDamage = talents[id].Damage(hook, BbDamageProbe.TrueDamage);
            TestAssert.Near(1.0, trueDamage.Multiplier, 1e-12, "talent " + id + " must not touch true damage (factor)");
            TestAssert.Near(0.0, trueDamage.Block, 1e-12, "talent " + id + " must not touch true damage (block)");
        }

        // Each hook's own shape, read on the axis that carries its number.
        TestAssert.Near(2.0, talents[631].Damage("CharOnPreDamage", BbDamageProbe.Physical).Block, 1e-12);
        TestAssert.Near(2.0, talents[614].Damage("CharOnPreDamage", BbDamageProbe.Monster).Block, 1e-12);
        TestAssert.Near(1.02, talents[531].Damage("CharOnPreDealDamage", BbDamageProbe.Physical).Multiplier, 1e-12);
        TestAssert.Near(0.97, talents[662].Damage("CharOnPreDamage", BbDamageProbe.Magic).Multiplier, 1e-12);
        // A hook that does not fire leaves the hit alone, and that reads as the neutral (1, 0) on both axes.
        foreach (var probe in new[] { BbDamageProbe.Physical, BbDamageProbe.AiNonHero })
        {
            var silent = talents[614].Damage("CharOnPreDamage", probe);
            TestAssert.Near(1.0, silent.Multiplier, 1e-12, "Tough Skin only fires against a monster");
            TestAssert.Near(0.0, silent.Block, 1e-12, "Tough Skin only fires against a monster");
        }
        TestAssert.Near(0.0, talents[631].Damage("CharOnPreDamage", BbDamageProbe.AiNonHero).Block, 1e-12, "Unyielding only fires against a champion");
        // Executioner reads the target's health percent, which the probe world answers 1 (full health): it never fires there.
        var executioner = talents[562].Damage("CharOnPreDealDamage", BbDamageProbe.Physical);
        TestAssert.Near(1.0, executioner.Multiplier, 1e-12, "Executioner is silent on a full-health probe target");
    }
}

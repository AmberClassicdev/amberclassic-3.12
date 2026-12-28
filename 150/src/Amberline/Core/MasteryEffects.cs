using System.Collections.Concurrent;
using System.Collections.ObjectModel;
using System.Globalization;
using Amberline.Data;
using Amberline.Scripting.BuildingBlocks;
using Amberline.Scripting.BuildingBlocks.Runtime;

namespace Amberline.Core;

/// <summary>
/// Typed combat hooks emitted by the 3.12 mastery scripts (TalentTree ids 511-762, scripts/Talents). Values describe the script
/// output; event consumers still decide when to apply a hook. The damage hooks themselves run live from the same scripts
/// (<c>BbLoadoutHooks</c>); these fields are the report's reading of them.
/// </summary>
public sealed record MasteryCombatEffects(
    double ArchmageAbilityPowerPercent = 0.0,
    double ArchmageDurationSeconds = 0.0,
    double StrengthOfSpiritHealthRegenPerMaxMana = 0.0,
    double UnyieldingDamageBlock = 0.0,
    double NonTrueDamageDealtMultiplier = 1.0,
    double NonTrueDamageTakenMultiplier = 1.0,
    double MonsterDamageBlock = 0.0,
    double SlowResist = 0.0,
    double Tenacity = 0.0,
    double BonusResistancePercent = 0.0,
    double NeutralBuffDurationPercent = 0.0,
    bool MonsterBuffs = false,
    bool MonsterBuffs2 = false,
    double ButcherMinionDamageBonus = 0.0);

/// <summary>
/// Typed summoner-spell and avatar variables from the 3.12 mastery scripts. Three tier-1 talents each write one <c>AvatarVars</c> flag at
/// their rank, which the <c>Spells/Summoner*</c> scripts read with <c>CO_EQUAL 1</c>: 511 Summoner's Wrath <c>offensiveMastery</c>
/// (Exhaust, Ignite, Ghost, Garrison), 611 Summoner's Resolve <c>defensiveMastery</c> (Cleanse, Heal, Smite, Barrier),
/// 711 Summoner's Insight <c>utilityMastery</c> (Revive, Teleport, Flash, Clarity, Clairvoyance). 722 Mastermind writes the
/// shared <c>SummonerCooldownBonus</c> every script's <c>AdjustCooldown</c> reads.
/// </summary>
public sealed record MasterySummonerEffects(
    double SummonerCooldownBonus = 0.0,
    double OffensiveMastery = 0.0,
    double DefensiveMastery = 0.0,
    double UtilityMastery = 0.0);

/// <summary>Typed progression, economy and death-timer mastery effects.</summary>
public sealed record MasteryEconomyEffects(
    double ExperiencePercentBonus = 0.0,
    double GoldPer10Bonus = 0.0,
    double RespawnTimePercent = 0.0,
    int StartingItem = 0,
    int StartingWard = 0,
    double StartingWardGold = 0.0,
    int StartingSnack = 0);

/// <summary>
/// Pure contribution from one already validated mastery page. The modifier
/// keys intentionally match RunePage and ItemData keys so the later stat
/// wiring can aggregate them without changing either owner.
/// </summary>
public sealed record MasteryContribution(
    IReadOnlyDictionary<string, double> Modifiers,
    MasteryCombatEffects Combat,
    MasterySummonerEffects Summoner,
    MasteryEconomyEffects Economy)
{
    public static MasteryContribution Empty { get; } = new(
        new ReadOnlyDictionary<string, double>(
            new Dictionary<string, double>(StringComparer.Ordinal)),
        new MasteryCombatEffects(),
        new MasterySummonerEffects(),
        new MasteryEconomyEffects());

    public bool IsEmpty => Modifiers.Count == 0 &&
                           Combat == new MasteryCombatEffects() &&
                           Summoner == new MasterySummonerEffects() &&
                           Economy == new MasteryEconomyEffects();
}

/// <summary>
/// The mastery page's contribution, read from the shipped <c>DATA/Talents/&lt;id&gt;.luaobj</c> scripts rather than
/// from a table of coefficients. Each allocated talent runs through <see cref="BbLoadoutReport"/> at its rank (batch
/// 140, step 1a: the same conversion the champions had in batches 86-112), and what its blocks wrote is landed on
/// this record: <c>UpdateSelfBuffStats</c>'s <c>BBIncStat</c> onto the modifiers and the economy fields, its
/// <c>BBInc*PAR*</c> and <c>BBIncMaxHealth</c> onto the pool modifiers, its <c>BBSpellBuffAdd</c> onto the combat fields
/// through the buff's own script, and the character hooks onto the damage fields through one synthetic hit.
/// The talent ids are the 3.12 tree's (511-762), which shares none with the 1.0.0.132 tree (211-463); the 3.12 release ships the scripts
/// without code, so they are written in scripts/Talents.
/// </summary>
public static class MasteryEffects
{
    // The 3.12 talents a field below is read from (DATA/Talents/TalentTree.xml, names from Menu/fontconfig_en_US.txt).
    private const int SummonersWrath = 511, Butcher = 514, Havoc = 531, Archmage = 553;
    private const int SummonersResolve = 611, ToughSkin = 614, Unyielding = 631, Relentless = 632, Tenacious = 642, LegendaryArmor = 652, HonorGuard = 662;
    private const int SummonersInsight = 711, Mastermind = 722, RunicAffinity = 732, Biscuiteer = 734, StrengthOfSpirit = 743, Explorer = 744;

    // The three economy accessors are the only IncStat names that land on a typed field instead of a modifier key.
    private static readonly Dictionary<string, string> EconomyLanding = new(StringComparer.Ordinal)
    {
        ["IncPercentEXPBonus"] = nameof(MasteryEconomyEffects.ExperiencePercentBonus),
        ["IncFlatGoldPer10Mod"] = nameof(MasteryEconomyEffects.GoldPer10Bonus),
        ["IncPercentRespawnTimeMod"] = nameof(MasteryEconomyEffects.RespawnTimePercent),
    };

    // The PAR-typed natives that land on a modifier key, as a format over the pool's kind (MP, Energy, ...): the stat
    // calculator keys its pools by kind (Flat{MP,Energy,...}PoolMod), as BBIncPermanentFlatPARPoolMod's live handler does.
    private static readonly Dictionary<string, string> ResourceLanding = new(StringComparer.Ordinal)
    {
        ["BBIncPercentPARPoolMod"] = "Percent{0}PoolMod",
        ["BBIncFlatPARPoolMod"] = "Flat{0}PoolMod",
        ["BBIncFlatPARRegenMod"] = "Flat{0}RegenMod",
        ["BBIncPercentPARRegenMod"] = "Percent{0}RegenMod",
    };

    private static readonly ConcurrentDictionary<string, MasteryContribution> Cache = new(StringComparer.Ordinal);

    /// <summary>
    /// The neutral-buff markers a utility talent adds (Talents/732, Runic Affinity, adds <c>MonsterBuffs</c>).
    /// Both shipped scripts are empty chunks: the factor belongs to the neutral death scripts that read the marker from the
    /// killer (see <c>Calculate</c>), so the loadout installs the marker as a live buff on its hero (<c>BbLoadoutHooks</c>).
    /// <c>MonsterBuffs2</c> stays: no talent adds it, but dragonApplicator and the Odin relic scripts still read it.
    /// </summary>
    public static readonly IReadOnlySet<string> NeutralBuffMarkers =
        new HashSet<string>(StringComparer.Ordinal) { "MonsterBuffs", "MonsterBuffs2" };

    public static MasteryContribution Calculate(MasteryPage page, int championLevel = 1)
    {
        ArgumentNullException.ThrowIfNull(page);
        if (championLevel is < 1 or > 18)
            throw new ArgumentOutOfRangeException(nameof(championLevel), "Champion level must be 1..18.");

        // Empty pages are the neutral default for synthetic/non-player heroes.
        // Keep the level validation above so malformed callers still fail, then
        // avoid walking the mastery definitions and allocating a dictionary.
        if (page.TotalPoints == 0)
            return MasteryContribution.Empty;

        // The report depends only on the allocation and the champion level, and HeroStats asks for it on every stat
        // refresh; the record is immutable, so the same page and level can share one answer.
        return Cache.GetOrAdd(Key(page, championLevel), _ => FromScripts(page, championLevel));
    }

    private static string Key(MasteryPage page, int championLevel) =>
        string.Join(",", page.Allocations.Select(pair =>
            pair.Key.ToString(CultureInfo.InvariantCulture) + ":" + pair.Value.ToString(CultureInfo.InvariantCulture))) +
        "@" + championLevel.ToString(CultureInfo.InvariantCulture);

    private static MasteryContribution FromScripts(MasteryPage page, int championLevel)
    {
        var talents = BbLoadoutReport.Talents(page.Allocations, championLevel);
        var modifiers = new Dictionary<string, double>(StringComparer.Ordinal);
        var economy = new Dictionary<string, double>(StringComparer.Ordinal);

        foreach (var talent in talents.Values)
        {
            foreach (var (accessor, delta) in talent.Stats)
            {
                if (delta == 0.0) continue;
                // Strength of Spirit's IncFlatHPRegenMod is RegenPercent x GetMaxPAR(PAR_MANA) / 5 (Talents/743
                // UpdateSelfBuffStats), read here with the probe's maximum mana of 1: a factor per point of mana, not a
                // flat row. It lands on the combat field the stat calculator multiplies by the final mana pool.
                if (talent.Id == StrengthOfSpirit && accessor == "IncFlatHPRegenMod") continue;
                if (EconomyLanding.TryGetValue(accessor, out var field)) Add(economy, field, delta);
                // Inc<Name> is the modifier key <Name>, the same names ItemData and RunePage use.
                else Add(modifiers, accessor.StartsWith("Inc", StringComparison.Ordinal) ? accessor[3..] : accessor, delta);
            }
            foreach (var ((native, type), delta) in talent.ResourceMods)
            {
                if (delta == 0.0) continue;
                if (ResourceLanding.TryGetValue(native, out var format))
                    Add(modifiers, string.Format(CultureInfo.InvariantCulture, format,
                        ((PrimaryResourceType)(int)type).StatKeyName()), delta);
            }
            // BBIncMaxHealth with IncCurrentHealth false: Durability (613) adds 1.5 x rank x level and Veteran's Scars (633) 30, both flat
            // pool rows (the percent step of Juggernaut, 643, counts them: 3.12 replays). They heal like any flat pool row here: the
            // non-healing part (m_NonHealingFlatHPPoolMod) is a buff payload field the static loadout contribution has no row for.
            if (talent.MaxHealth != 0.0) Add(modifiers, "FlatHPPoolMod", talent.MaxHealth);
        }

        return new MasteryContribution(
            new ReadOnlyDictionary<string, double>(modifiers),
            Combat(talents),
            SummonerEffects(talents),
            new MasteryEconomyEffects(
                ExperiencePercentBonus: Take(economy, nameof(MasteryEconomyEffects.ExperiencePercentBonus)),
                GoldPer10Bonus: Take(economy, nameof(MasteryEconomyEffects.GoldPer10Bonus)),
                RespawnTimePercent: Take(economy, nameof(MasteryEconomyEffects.RespawnTimePercent)),
                // Biscuiteer and Explorer: what the champion holds when the game starts (ProductionMatchComposition).
                StartingItem: (int)Avatar(talents, Biscuiteer, "MasteryStartingItem"),
                StartingWard: (int)Avatar(talents, Explorer, "MasteryStartingWard"),
                StartingWardGold: Avatar(talents, Explorer, "MasteryStartingWardGold"),
                StartingSnack: (int)Avatar(talents, Biscuiteer, "MasteryStartingSnack")));
    }

    // ------------------------------------------------------------------------------------------------------------
    // Combat fields — each is one shipped talent's own hook, its marker buff's script or its AvatarVars write
    // ------------------------------------------------------------------------------------------------------------

    private static MasteryCombatEffects Combat(IReadOnlyDictionary<int, BbTalentReport> talents)
    {
        // Archmage (553) asks for MasteryBlastBuff with NextBuffVars.PercentMod {0.0125 .. 0.05}; the
        // buff's own BuffOnUpdateActions scales the flat AP pool, so the report runs it with the holder's stats reading 1
        // and the captured add is the factor. The live buff is BbLoadoutHooks' (it keeps its own update loop).
        var archmage = Buff(talents, Archmage);

        // Runic Affinity (732) adds MonsterBuffs with BUFF_RENEW_EXISTING; the script is an
        // empty chunk, so the only thing it says is which marker it added.
        var markers = talents.TryGetValue(RunicAffinity, out var runic)
            ? runic.Buffs.Select(buff => buff.Name).ToHashSet(StringComparer.Ordinal)
            : new HashSet<string>(StringComparer.Ordinal);

        return new MasteryCombatEffects(
            ArchmageAbilityPowerPercent: Stat(archmage, "IncFlatMagicDamageMod"),
            ArchmageDurationSeconds: Duration(archmage),
            StrengthOfSpiritHealthRegenPerMaxMana: talents.TryGetValue(StrengthOfSpirit, out var spirit)
                ? spirit.Stats.GetValueOrDefault("IncFlatHPRegenMod") : 0.0,
            // Unyielding (631): CharOnPreDamage takes {1, 2} off every non-true hit of a champion.
            UnyieldingDamageBlock: Block(talents, Unyielding, "CharOnPreDamage", BbDamageProbe.Physical),
            // Havoc (531): CharOnPreDealDamage multiplies a non-true hit by {1.0067, 1.0133, 1.02}.
            NonTrueDamageDealtMultiplier: Multiplier(talents, Havoc, "CharOnPreDealDamage", BbDamageProbe.Physical),
            // Honor Guard (662): CharOnPreDamage multiplies a non-true hit by 0.97.
            NonTrueDamageTakenMultiplier: Multiplier(talents, HonorGuard, "CharOnPreDamage", BbDamageProbe.Physical),
            // Tough Skin (614): CharOnPreDamage blocks {1, 2} of a monster's hit.
            MonsterDamageBlock: Block(talents, ToughSkin, "CharOnPreDamage", BbDamageProbe.Monster),
            // The three shares the stat calculator applies itself: slows, disables and bonus resistances.
            SlowResist: Avatar(talents, Relentless, "MasteryRelentlessAmt"),
            Tenacity: Avatar(talents, Tenacious, "MasteryTenaciousAmt"),
            BonusResistancePercent: Avatar(talents, LegendaryArmor, "MasteryLegendaryArmorAmt"),
            // The 1.20 neutral-buff duration factor is the shipped death scripts' own: the 132 Spells/CrestoftheAncientGolem.luaobj
            // and BlessingoftheLizardElder.luaobj multiply the new duration by 1.2 when the killer holds MonsterBuffs (126 read
            // 1.15 / 1.3 for MonsterBuffs / MonsterBuffs2), which is Runic Affinity's "by 20%". Batch 196: BbLoadoutHooks installs
            // the marker live on its hero (NeutralBuffMarkers), so those scripts apply the factor; this is the report's reading.
            NeutralBuffDurationPercent: markers.Contains("MonsterBuffs") ? 0.20 : 0.0,
            MonsterBuffs: markers.Contains("MonsterBuffs"),
            MonsterBuffs2: markers.Contains("MonsterBuffs2"),
            // Butcher (514) adds no buff: it writes AvatarVars.MasteryButcher and MasteryButcherAmt {2, 4}, and the
            // Spells/APBonusDamageToTowers.luaobj every hero carries adds that amount in its BuffOnHitUnit to a hit on an AI non-turret
            // (Patches/APBonusDamageToTowers.lua adds the live part of the other 3.12 masteries to it).
            ButcherMinionDamageBonus: Avatar(talents, Butcher, "MasteryButcherAmt"));
    }

    /// <summary>
    /// The single marker buff the talent's self-buff hooks asked for (553 MasteryBlastBuff). The probe world recorded the add when the
    /// script's own gate opened; when it never did, the buff comes from the <c>BBSpellBuffAdd</c> block the script carries.
    /// </summary>
    private static BbLoadoutBuffAdd? Buff(IReadOnlyDictionary<int, BbTalentReport> talents, int id)
    {
        if (!talents.TryGetValue(id, out var talent)) return null;
        if (talent.Buffs.LastOrDefault() is { } captured) return captured;
        foreach (var (hook, block) in talent.Binding.Script.Walk())
        {
            if (hook is not ("UpdateSelfBuffActions" or "UpdateSelfBuffStats")) continue;
            if (!string.Equals(block.Function, "BBSpellBuffAdd", StringComparison.Ordinal)) continue;
            if (block.Text("BuffName") is not { Length: > 0 } name) continue;
            return new BbLoadoutBuffAdd(name, block.Number("Duration") ?? 0.0, new BbTable());
        }
        return null;
    }

    /// <summary>What the buff's own script adds to a stat, with the holder's stats reading 1 (a pure factor).</summary>
    private static double Stat(BbLoadoutBuffAdd? add, string accessor)
    {
        if (add is null) return 0.0;
        var stats = BbLoadoutReport.BuffStats(add);
        return stats.TryGetValue(accessor, out var value) ? value : 0.0;
    }

    private static double Duration(BbLoadoutBuffAdd? add) => add?.Duration ?? 0.0;

    /// <summary>The factor a damage hook leaves on a hit (Havoc 531, Honor Guard 662).</summary>
    private static double Multiplier(IReadOnlyDictionary<int, BbTalentReport> talents, int id, string hook,
        BbDamageProbe probe) =>
        talents.TryGetValue(id, out var talent) ? talent.Damage(hook, probe).Multiplier : 1.0;

    /// <summary>The flat block a damage hook takes off a hit (Tough Skin 614, Unyielding 631).</summary>
    private static double Block(IReadOnlyDictionary<int, BbTalentReport> talents, int id, string hook,
        BbDamageProbe probe) =>
        talents.TryGetValue(id, out var talent) ? talent.Damage(hook, probe).Block : 0.0;

    // ------------------------------------------------------------------------------------------------------------
    // Summoner fields — the AvatarVars the feeder scripts write
    // ------------------------------------------------------------------------------------------------------------

    /// <summary>
    /// The summoner fields are the <c>AvatarVars</c> the feeders write in <c>SetVarsByLevel</c>, read back per talent:
    /// 511 <c>offensiveMastery</c>, 611 <c>defensiveMastery</c> and 711 <c>utilityMastery</c> (each <c>TalentLevel</c>, so 1),
    /// 722 <c>SummonerCooldownBonus</c> {0.04, 0.07, 0.10}. Each probe owns its own loadout, so a key is read from
    /// the one feeder that writes it and an unallocated feeder's unwritten (nil) key reads 0 here. The improved values
    /// themselves are the summoner scripts' own branches on those flags (Ghost 0.35, Flash 285, ...), which
    /// <c>BbSummonerModule</c> runs against the same table.
    /// </summary>
    private static MasterySummonerEffects SummonerEffects(IReadOnlyDictionary<int, BbTalentReport> talents) => new(
        SummonerCooldownBonus: Avatar(talents, Mastermind, "SummonerCooldownBonus"),
        OffensiveMastery: Avatar(talents, SummonersWrath, "offensiveMastery"),
        DefensiveMastery: Avatar(talents, SummonersResolve, "defensiveMastery"),
        UtilityMastery: Avatar(talents, SummonersInsight, "utilityMastery"));

    /// <summary>One number the talent wrote in <c>AvatarVars</c>, 0 without the talent.</summary>
    private static double Avatar(IReadOnlyDictionary<int, BbTalentReport> talents, int id, string key) =>
        talents.TryGetValue(id, out var talent) ? talent.Avatar(key) : 0.0;

    private static void Add(IDictionary<string, double> modifiers, string name, double value)
    {
        if (value == 0.0) return;
        modifiers[name] = modifiers.TryGetValue(name, out var previous)
            ? previous + value
            : value;
    }

    private static double Take(IDictionary<string, double> values, string name) =>
        values.TryGetValue(name, out var value) ? value : 0.0;
}

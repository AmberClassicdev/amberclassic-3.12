-- NOT RETAIL. APBonusDamageToTowers, the internal buff every champion carries (1.0.0.132 script). In 1.0.0.132 it holds the live part of
--   the masteries, which it reads from AvatarVars; Butcher (514) and Bladed Armor (624) still go through its own blocks. This patch adds
--   the live part of the other 3.12 masteries the same way. Where Riot's 3.12 server kept these blocks is not known: the release ships no
--   code. The values come from Talents/<id>.lua, which give their sources.
-- 511 Ignite: +5 and +5 while it is on cooldown (values: client text). 541: twice the share on a melee champion. 611 Heal: +5 Health per
--   level (client text).
-- 612: the share of missing Health, per second. 651: every 0.5 s, enemy champions in sight within 700 (LoL wiki, page Defender; the period from
--   the replays of 3.11 to 3.13: 1,440 changes of 1 to 3 armor and magic resist come two updates of 0.25 s after the last, 66 come one
--   after). 712: MasteryInitiator, 5 seconds, measured on 3.12 replays.
-- 544: magic damage before the attack's own, never on a turret. 551: client text, 2 seconds. 751: 3 and 5 gold, 5 seconds (client text).
-- Tenacity (642, items, Courage, Burning Agony, Ionian Fervor, Cleanse): one rule for every source (patch notes V3.01: champions "now gain tenacity instead",
--   it "stacks with item tenacity, mastery tenacity and Cleanse"). In the 3.11 to 3.13 replays (3,500 enemy buffs on a champion with some, against
--   mPercentCCReduction) it shortens stuns, silences, taunts, slows, snares, fears, charms, blinds and flees, never below 0.3 s: a control of 0.25 s
--   lasts 0.3 s. Every other type keeps its duration, knock-ups and knock-backs (555 of 555) included.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "offensiveMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellName, DestVar = "SummonerName", OwnerVar = "Owner", SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, SpellSlotValue = 0 } },
      { Function = BBIf, Params = { Src1Var = "SummonerName", CompareOp = CO_EQUAL, Value2 = "SummonerDot" }, SubBlocks = {
        { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellCooldownTime, DestVar = "SummonerCooldown", OwnerVar = "Owner", SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, SpellSlotValue = 0 } },
        { Function = BBIf, Params = { Src1Var = "SummonerCooldown", CompareOp = CO_GREATER_THAN, Value2 = 0 }, SubBlocks = {
          { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 5 } },
          { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 5 } },
        } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellName, DestVar = "SummonerName", OwnerVar = "Owner", SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, SpellSlotValue = 1 } },
      { Function = BBIf, Params = { Src1Var = "SummonerName", CompareOp = CO_EQUAL, Value2 = "SummonerDot" }, SubBlocks = {
        { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellCooldownTime, DestVar = "SummonerCooldown", OwnerVar = "Owner", SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, SpellSlotValue = 1 } },
        { Function = BBIf, Params = { Src1Var = "SummonerCooldown", CompareOp = CO_GREATER_THAN, Value2 = 0 }, SubBlocks = {
          { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 5 } },
          { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 5 } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "MasteryLethalityAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "CritDamage", SrcVar = "MasteryLethalityAmt", SrcVarTable = "AvatarVars" } },
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_MELEE }, SubBlocks = {
        { Function = BBMath, Params = { DestVar = "CritDamage", MathOp = MO_MULTIPLY, Src1Var = "CritDamage", Src1Value = 0, Src2Value = 2 } },
      } },
      { Function = BBIncStat, Params = { Stat = IncFlatCritDamageMod, TargetVar = "Owner", DeltaVar = "CritDamage", Delta = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "defensiveMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellName, DestVar = "SummonerName", OwnerVar = "Owner", SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, SpellSlotValue = 0 } },
      { Function = BBIf, Params = { Src1Var = "SummonerName", CompareOp = CO_EQUAL, Value2 = "SummonerHeal" }, SubBlocks = {
        { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "OwnerLevel" } },
        { Function = BBMath, Params = { DestVar = "HealHealth", MathOp = MO_MULTIPLY, Src1Var = "OwnerLevel", Src1Value = 0, Src2Value = 5 } },
        { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", DeltaVar = "HealHealth", Delta = 0 } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { Function = GetSlotSpellName, DestVar = "SummonerName", OwnerVar = "Owner", SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, SpellSlotValue = 1 } },
      { Function = BBIf, Params = { Src1Var = "SummonerName", CompareOp = CO_EQUAL, Value2 = "SummonerHeal" }, SubBlocks = {
        { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "OwnerLevel" } },
        { Function = BBMath, Params = { DestVar = "HealHealth", MathOp = MO_MULTIPLY, Src1Var = "OwnerLevel", Src1Value = 0, Src2Value = 5 } },
        { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", DeltaVar = "HealHealth", Delta = 0 } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "MasteryPerseveranceAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBGetPAROrHealth, Params = { Function = GetHealthPercent, OwnerVar = "Owner", DestVar = "HealthPERC", PARType = PAR_MANA } },
      { Function = BBMath, Params = { DestVar = "MissingHealth", MathOp = MO_SUBTRACT, Src1Value = 1, Src2Var = "HealthPERC", Src2Value = 0 } },
      { Function = BBMath, Params = { DestVar = "BonusRegen", MathOp = MO_MULTIPLY, Src1Var = "MissingHealth", Src1Value = 0, Src2Var = "MasteryPerseveranceAmt", Src2Value = 0, Src2VarTable = "AvatarVars" } },
      { Function = BBMath, Params = { DestVar = "BonusRegen", MathOp = MO_DIVIDE, Src1Var = "BonusRegen", Src1Value = 0, Src2Value = 5 } },
      { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", DeltaVar = "BonusRegen", Delta = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "MasteryDefenderAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "DefenderBonus", Src1VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", DeltaVar = "DefenderBonus", DeltaVarTable = "InstanceVars", Delta = 0 } },
        { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", DeltaVar = "DefenderBonus", DeltaVarTable = "InstanceVars", Delta = 0 } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "MasteryWandererAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "MasteryInitiator" }, SubBlocks = {
        { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", DeltaVar = "MasteryWandererAmt", DeltaVarTable = "AvatarVars", Delta = 0 } },
      } },
    } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "MasteryDefenderAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "DefenderTime", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "DefenderCount", SrcValue = 0 } },
        { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 700, Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
          { Function = BBCanSeeTarget, Params = { ViewerVar = "Owner", TargetVar = "Unit", ResultVar = "CanSee" } },
          { Function = BBIf, Params = { Src1Var = "CanSee", CompareOp = CO_EQUAL, Value2 = true }, SubBlocks = {
            { Function = BBMath, Params = { DestVar = "DefenderCount", MathOp = MO_ADD, Src1Var = "DefenderCount", Src1Value = 0, Src2Value = 1 } },
          } },
        } },
        { Function = BBMath, Params = { DestVar = "DefenderBonus", MathOp = MO_MULTIPLY, Src1Var = "DefenderCount", Src1Value = 0, Src2Var = "MasteryDefenderAmt", Src2Value = 0, Src2VarTable = "AvatarVars", DestVarTable = "InstanceVars" } },
      } },
    } },
  } },
  { Global = "BuffOnHitUnitBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "MasterySpellswordAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "SpellswordPower" } },
        { Function = BBMath, Params = { DestVar = "SpellswordDamage", MathOp = MO_MULTIPLY, Src1Var = "SpellswordPower", Src1Value = 0, Src2Var = "MasterySpellswordAmt", Src2Value = 0, Src2VarTable = "AvatarVars" } },
        -- Under 1 (less than 20 ability power) Riot deals nothing: 3.11 and 3.12 replays, 1 233 of 1 241 such attacks of
        -- 13 champions show no hit of that size, while those worth 1.05 and more show it.
        { Function = BBIf, Params = { Src1Var = "SpellswordDamage", CompareOp = CO_GREATER_THAN_OR_EQUAL, Value2 = 1 }, SubBlocks = {
          { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0, DamageVar = "SpellswordDamage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "MasteryFrenzy", Src1VarTable = "AvatarVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "HitResult", CompareOp = CO_EQUAL, Value2 = HIT_Critical }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasterAttackSpeedBuff", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "MasteryPickpocket", Src1VarTable = "AvatarVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "MasteryPickpocketCD" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "PickpocketGold", SrcValue = 3 } },
          { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_MELEE }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "PickpocketGold", SrcValue = 5 } },
          } },
          { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "PickpocketGold" } },
          { Function = BBMath, Params = { DestVar = "PickpocketTotal", MathOp = MO_ADD, Src1Var = "PickpocketTotal", Src1Value = 0, Src2Var = "PickpocketGold", Src2Value = 0, Src1VarTable = "InstanceVars", DestVarTable = "InstanceVars" } },
          { Function = BBSetVarInTable, Params = { DestVar = "TotalGold", DestVarTable = "NextBuffVars", SrcVar = "PickpocketTotal", SrcVarTable = "InstanceVars" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasteryPickpocketCD", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
        } },
      } },
    } },
  } },
  { Global = "BuffOnDealDamageBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "MasteryWandererAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasteryInitiator", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
    } },
  } },
  { Global = "BuffOnTakeDamageBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "MasteryWandererAmt", Src1VarTable = "AvatarVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasteryInitiator", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
    } },
  } },
  { Global = "BuffOnAllowAddBuildingBlocks", Append = {
    { Function = BBGetStat, Params = { Stat = GetPercentHardnessMod, TargetVar = "Owner", DestVar = "Tenacity" } },
    { Function = BBIf, Params = { Src1Var = "Tenacity", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_DIFFERENT_TEAM, Src2Var = "Attacker" }, SubBlocks = {
        { Function = BBMath, Params = { DestVar = "TenacityLeft", MathOp = MO_SUBTRACT, Src1Value = 1, Src2Var = "Tenacity", Src2Value = 0 } },
        { Function = BBMath, Params = { DestVar = "Shorter", MathOp = MO_MULTIPLY, Src1Var = "Duration", Src1Value = 0, Src2Var = "TenacityLeft", Src2Value = 0 } },
        { Function = BBMath, Params = { DestVar = "Shorter", MathOp = MO_MAX, Src1Value = 0.3, Src2Var = "Shorter", Src2Value = 0 } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Snare }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Slow }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Fear }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Sleep }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Stun }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Taunt }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Silence }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Blind }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Charm }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
        { Function = BBIf, Params = { Src1Var = "Type312", CompareOp = CO_EQUAL, Value2 = BUFF_Flee }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Duration", SrcVar = "Shorter" } },
        } },
      } },
    } },
  } },
}

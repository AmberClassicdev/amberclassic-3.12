-- NOT RETAIL: written for Amberline (150/scripts/README.md). Master Yi, the Wuju Bladesman, 3.12.0.258 (kit of 3.10). Riot = the 3.12
-- replays (two games with Master Yi). He always carries MasterYiPassive. An attack that lands counts for Double Strike and takes 1 s off
-- Alpha Strike's cooldown (tooltip). WujuStyleVisual, the glow of the passive part of Wuju Style, stands while Wuju Style is ready and he
-- is not hidden by Alpha Strike (Riot). Tooltips: Alpha Strike's @f1@ is what a critical strike adds; Wuju Style's @f1@ is Effect1 percent
-- of his attack damage without that part and @f2@ the attack damage part of the true damage, a whole number (Riot: 14.16 and 31 for 155.8).
-- Highlander's passive: a champion kill or assist leaves 30 percent of the remaining cooldown of Q, W and E, while Highlander lasts or not
-- (Riot). MasterYiBladeManager holds the blade of skin 2. Not used: MasterYiTauntManager and MeditateDefense, which the 3.12 client names
-- and no replay shows.
CharOnActivateBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasterYiPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasterYiRunSpeed",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "YiSkin" } },
  { Function = BBIf, Params = { Src1Var = "YiSkin", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "MasterYiBladeManager",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
}
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "AlphaStrike", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AlphaStrike",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 3,
        BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
CharOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 1, DestVar = "Left", MathOp = MO_SUBTRACT } },
      { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, SlotNumber = 0, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
    } },
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "DoubleStrike" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DoubleStrikeStacks",
          BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 3, NumberOfStacks = 1,
          Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Hits", TargetVar = "Owner", CasterVar = "Owner",
          BuffName = "DoubleStrikeStacks" } },
      { Function = BBIf, Params = { Src1Var = "Hits", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "DoubleStrike",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSpellBuffClear, Params = { TargetVar = "Owner", BuffName = "DoubleStrikeStacks" } },
      } },
    } },
  } },
}
CharOnKillUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "RLevel", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "RLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.3, DestVar = "Left", MathOp = MO_MULTIPLY } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 0, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.3, DestVar = "Left", MathOp = MO_MULTIPLY } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 1, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.3, DestVar = "Left", MathOp = MO_MULTIPLY } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 2, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
      } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_R_OnBuffKill.troy", BindObjectVar = "Owner",
          BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
CharOnAssistUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "RLevel", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "RLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.3, DestVar = "Left", MathOp = MO_MULTIPLY } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 0, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.3, DestVar = "Left", MathOp = MO_MULTIPLY } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 1, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
      } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.3, DestVar = "Left", MathOp = MO_MULTIPLY } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 2, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
      } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_R_OnBuffKill.troy", BindObjectVar = "Owner",
          BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Hidden", SrcValue = 0 } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AlphaStrike" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Hidden", SrcValue = 1 } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AlphaStrikeTeleport" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Hidden", SrcValue = 1 } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleSuperChargedVisual" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Hidden", SrcValue = 1 } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "Glows", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Hidden", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "EWait", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
      { Function = BBIf, Params = { Src1Var = "EWait", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Glows", SrcValue = 1 } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Glows", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "WujuStyleVisual" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleVisual",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleVisual" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Drop", SrcValue = 1 } },
      { Function = BBIf, Params = { Src1Var = "Hidden", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AlphaStrike" }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "AlphaOut", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Drop", SrcValue = 0 } },
          } },
        } },
      } },
      { Function = BBIf, Params = { Src1Var = "Drop", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleVisual",
            ResetDuration = 0 } },
      } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBGetStat, Params = { Stat = GetFlatCritDamageMod, TargetVar = "Owner", DestVar = "CritBonus" } },
    { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Value = 1, DestVar = "CritBonus", MathOp = MO_ADD } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Share", Effect = 6, SpellName = "AlphaStrike" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Share", Src2Value = 0, DestVar = "Tip",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Tip", Src1Value = 0, Src2Var = "CritBonus", Src2Value = 0, DestVar = "Tip",
        MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Tip", Index = 1, SlotNumber = 0, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "ELevel", SrcValue = 1 } },
    } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 1, SpellName = "WujuStyle", LevelVar = "ELevel" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
    { Function = BBSetVarInTable, Params = { DestVar = "Own", SrcVar = "WujuGain", SrcVarTable = "CharVars" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Own", Src2Value = 0, DestVar = "Bare",
        MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Bare", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Tip",
        MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Tip", Index = 1, SlotNumber = 2, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "WujuStyle", LevelVar = "ELevel" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Tip",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Tip", Src1Value = 0, Src2Value = 0, DestVar = "Tip", MathOp = MO_ROUND } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Tip", Index = 2, SlotNumber = 2, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

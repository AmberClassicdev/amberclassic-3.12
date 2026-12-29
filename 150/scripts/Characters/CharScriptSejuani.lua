-- NOT RETAIL: written for Amberline (150/scripts/README.md). Sejuani, the Winter's Wrath, 3.12.0.258, with her 3.12 abilities. Riot = one
-- 3.12 replay and two 3.11 replays with Sejuani. A basic attack that lands gives Frost Armor and, once Permafrost is learned, Frost. Flail
-- of the Northern Winds' @f1@ is Effect6 percent of her bonus health (Riot: 11.4 to 108.8). Permafrost's icon is its second one while a
-- unit with Frost is in reach (Riot sends it ten times a second; here on change). SejuaniRunSpeed is the shipped 1.0.0.132 script: Riot's
-- 3.12 server still changes her run at the same speeds.
CharOnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "FrostArmorEnd", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Bright", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniRunSpeed",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
CharOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  -- An attack on a turret, an inhibitor or the nexus gives no Frost Armor (1 of 45 in 3.11 to 3.13, 218 of 244 on the rest).
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_AI }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "FrostArmorEnd", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
        DestVar = "Left", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
    { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 2, DestVar = "Left", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 6, DestVar = "Left", MathOp = MO_MIN } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "FrostArmorEnd",
        DestVarTable = "CharVars", MathOp = MO_ADD } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveStacks",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 0, DurationVar = "Left", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
        IsHiddenOnClient = false } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveDisplay",
        ResetDuration = 0 } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveDisplay",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 0, DurationVar = "Left", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
        IsHiddenOnClient = true } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
        { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "Side" } },
          { Function = BBIf, Params = { Src1Var = "Side", Value2 = TEAM_CHAOS, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "SejuaniFrostChaos",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
          { Function = BBElse, Params = {}, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "SejuaniFrost",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "SejuaniWintersClaw", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRange", SpellName = "SejuaniWintersClaw" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 0, RangeVar = "Reach",
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "Side" } },
      { Function = BBIf, Params = { Src1Var = "Side", Value2 = TEAM_CHAOS, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrostChaos" }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrostBuffer",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
              NumberOfStacks = 1, Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = true } },
        } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrost" }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrostBuffer",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
              NumberOfStacks = 1, Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = true } },
        } },
      } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetStat, Params = { Stat = GetFlatHPPoolMod, TargetVar = "Owner", DestVar = "BonusHealth" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 6, SpellName = "SejuaniNorthernWinds" } },
    { Function = BBMath, Params = { Src1Var = "BonusHealth", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Part",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0.01, DestVar = "Part", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Part", Index = 1, SlotNumber = 1, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.1, TrackTimeVar = "LastIcon",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Bright", SrcValue = 0 } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRange", SpellName = "SejuaniWintersClaw" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 0, RangeVar = "Reach",
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "Side" } },
      { Function = BBIf, Params = { Src1Var = "Side", Value2 = TEAM_CHAOS, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrostChaos" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Bright", SrcValue = 1 } },
        } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrost" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Bright", SrcValue = 1 } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Bright", Src2Var = "Bright", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Bright", DestVarTable = "CharVars", SrcVar = "Bright" } },
      { Function = BBMath, Params = { Src1Var = "Bright", Src1Value = 0, Src2Value = 1, DestVar = "Icon", MathOp = MO_ADD } },
      { Function = BBSetSlotSpellIcon, Params = { OwnerVar = "Owner", SlotType = SpellSlots, SlotNumber = 2,
          SpellbookType = SPELLBOOK_CHAMPION, IconIndex = 0, IconIndexVar = "Icon" } },
    } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

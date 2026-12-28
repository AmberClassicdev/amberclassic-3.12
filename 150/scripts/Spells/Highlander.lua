-- NOT RETAIL: written for Amberline (150/scripts/README.md). Highlander (R), 3.12.0.258: for Effect1 s Effect3 percent movement speed,
-- Effect2 percent attack speed, no slows. A champion kill or assist adds Effect4 s to what is left (Riot: 11.99 s with 7.99 left). Riot =
-- the 3.12 replays (two games with Master Yi). The glow starts as MasterYi_Base_R_Buf and turns at the next update into _Lvl2 or _Lvl3 with
-- his movement speed, not the rank: the first at 463, _Lvl2 at 486 and 499, _Lvl3 from 513 on; the limits 475 and 500 between those are a
-- choice. From the same speed as _Lvl3 he runs with Run_HASTE, else RUN_FAST.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 1, SpellName = "Highlander", LevelVar = "Level" } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell4", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Highlander",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1, Duration = 0,
      DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Slow } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Haste", DestVarTable = "InstanceVars", Effect = 3, SpellName = "Highlander",
      LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Haste", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Haste",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Speed", DestVarTable = "InstanceVars", Effect = 2, SpellName = "Highlander",
      LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Speed", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Speed",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBSetVarInTable, Params = { DestVar = "Run", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_R_Buf.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 256, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = 1 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "Pace" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "Pace", Value2 = 475, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 2 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Pace", Value2 = 500, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 3 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Want", Src2Var = "Shown", Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBIf, Params = { Src1Var = "Want", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_R_Buf.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 256, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Want", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_R_Buf_Lvl2.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 256, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Want", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_R_Buf_Lvl3.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 256, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcVar = "Want" } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "Run", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "Want", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Run", SrcValue = 2 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Run", Src2Var = "Run", Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Run", DestVarTable = "InstanceVars", SrcVar = "Run" } },
    { Function = BBIf, Params = { Src1Var = "Run", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Fast", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Haste", OwnerVar = "Owner" } },
    } },
  } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Slow, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSay, Params = { OwnerVar = "Owner", ToSay = "game_lua_Highlander" } },
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
  } },
}
BuffOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "Highlander", DestVar = "Left" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "More", Effect = 4, SpellName = "Highlander", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Var = "More", Src2Value = 0, DestVar = "Left", MathOp = MO_ADD } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "Highlander", ResetDuration = 0, ResetDurationVar = "Left" } },
  } },
}
BuffOnAssistBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "Highlander", DestVar = "Left" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "More", Effect = 4, SpellName = "Highlander", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Var = "More", Src2Value = 0, DestVar = "Left", MathOp = MO_ADD } },
    { Function = BBSpellBuffRenew, Params = { TargetVar = "Owner", BuffName = "Highlander", ResetDuration = 0, ResetDurationVar = "Left" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
}

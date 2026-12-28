-- NOT RETAIL: written for Amberline (150/scripts/README.md). Courage (W), 3.12.0.258: for Effect4 s Effect2 percent less physical and magic
-- damage, and an enemy's crowd control is 30 percent shorter (tooltip; the types are those of the shipped tenacity buff). Riot also sends
-- the crowd control reduction as a stat of 0.3; the server has no such stat to send. The effects are those of the 3.12 stub, bones and
-- order from the 4.17 traffic (RiotZed notes); the shoulder bones are the R_Shoulde_Pad and L_Shoulde_Pad of his 3.12 skeleton.
-- Buff type 22 is the charm (AhriSeduce in the 3.12 replays), written as a number: its script constant has had two names.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 4, SpellName = "GarenW", LevelVar = "Level" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenW",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Less", DestVarTable = "InstanceVars", Effect = 2, SpellName = "GarenW",
      LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Less", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Less",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_w_cas.troy", BindObjectVar = "Owner",
      BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_w_avatar.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_w_shoulder_r.troy", BindObjectVar = "Owner",
      BoneName = "R_Shoulde_Pad", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_w_shoulder_l.troy", BindObjectVar = "Owner",
      BoneName = "L_Shoulde_Pad", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_w_buff.troy", BindObjectVar = "Owner",
      BoneName = "C_BUFFBONE_GLB_LAYOUT_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Shield",
      EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentPhysicalReduction, TargetVar = "Owner", Delta = 0, DeltaVar = "Less",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentMagicReduction, TargetVar = "Owner", Delta = 0, DeltaVar = "Less",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Snare, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Slow, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Fear, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = 22, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Sleep, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Stun, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Taunt, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Silence, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Blind, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Duration", Src1Value = 0, Src2Value = 0.7, DestVar = "Duration", MathOp = MO_MULTIPLY } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Shield", EffectIDVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_w_avatar_fade.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}

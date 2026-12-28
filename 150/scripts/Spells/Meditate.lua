-- NOT RETAIL: written for Amberline (150/scripts/README.md). Meditate (W), 3.12.0.258: a channel of 4 s. Each half second from its start
-- half of Effect1 + Coefficient x ability power, 1 percent more for each percent of health missing at that moment; Effect3 percent less
-- physical and magic damage, half as much less from turrets (tooltip). Riot = the 3.12 replays (two games with Master Yi). eight heals,
-- 27.46 at 85 percent missing at the first rank.
ChannelDuration = 4
ChannelingStartBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Meditate",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Heal, MaxStack = 1, NumberOfStacks = 1, Duration = 4,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
ChannelingCancelStopBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Meditate", ResetDuration = 0 } },
}
ChannelingSuccessStopBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Meditate", ResetDuration = 0 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_W_Cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_W_Buf.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastHeal",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "Now", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Part",
        MathOp = MO_DIVIDE } },
    { Function = BBMath, Params = { Src1Value = 2, Src2Var = "Part", Src2Value = 0, DestVar = "Missing", MathOp = MO_SUBTRACT } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Tick", Effect = 1, SpellName = "Meditate", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "Meditate" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Tick", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Tick",
        MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Tick", Src1Value = 0, Src2Value = 0.5, DestVar = "Tick", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Tick", Src1Value = 0, Src2Var = "Missing", Src2Value = 0, DestVar = "Tick",
        MathOp = MO_MULTIPLY } },
    { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Tick" } },
  } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_W_Dmg.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Less", Effect = 3, SpellName = "Meditate", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Less", Src1Value = 0, Src2Value = 0.01, DestVar = "Less", MathOp = MO_MULTIPLY } },
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Less", Src1Value = 0, Src2Value = 0.5, DestVar = "Less", MathOp = MO_MULTIPLY } },
    } },
    { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Less", Src2Value = 0, DestVar = "Keep", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Keep", Src2Value = 0, DestVar = "DamageAmount",
        MathOp = MO_MULTIPLY } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
}

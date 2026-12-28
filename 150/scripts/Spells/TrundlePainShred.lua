-- Trundle, Subjugate: the armor and magic resist drained. NOT RETAIL: rewritten by hand after the 1.0.0.132 script (see TrundlePain.lua).
-- 20% of the target's armor and magic resist at the cast, then 4% more four times, at the next pass and 1, 2 and 3 seconds later, kept until 8 seconds.
-- The tooltip says 40% (Effect2), but Riot's 3.11 server stops at 36%: 93.66 armor, 74.93, 71.18, 67.44, then 122.7 to 98.13, 93.22, 88.32, 83.41 and
-- 78.5; Trundle's own armor moves by the same steps and never by a fifth in the 7 casts that show it. trundle_r_grow on him with each step.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetArmor, Params = { TargetVar = "Owner", DestVar = "OwnerArmor", DestVarTable = "InstanceVars" } },
  { Function = BBGetSpellBlock, Params = { TargetVar = "Owner", DestVar = "OwnerMR", DestVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Share", DestVarTable = "InstanceVars", SrcValue = 0.2 } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "trundleultparticle.troy", Flags = 0, EffectIDVar = "Drained", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "TrundlePainBuff", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 8.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Drained", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "OwnerArmor", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "OwnerArmor", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Var = "Share", Src2Value = 0, Src2VarTable = "InstanceVars", DestVar = "Taken", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Taken", Src1Value = 0, Src2Value = -1, DestVar = "Lost", MathOp = MO_MULTIPLY } },
      { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", DeltaVar = "Lost", Delta = 0 } },
      { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Attacker", DeltaVar = "Taken", Delta = 0 } },
    } },
  { Function = BBIf, Params = { Src1Var = "OwnerMR", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "OwnerMR", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Var = "Share", Src2Value = 0, Src2VarTable = "InstanceVars", DestVar = "Taken", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Taken", Src1Value = 0, Src2Value = -1, DestVar = "Lost", MathOp = MO_MULTIPLY } },
      { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", DeltaVar = "Lost", Delta = 0 } },
      { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Attacker", DeltaVar = "Taken", Delta = 0 } },
    } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTimeExecuted", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Share", Src1VarTable = "InstanceVars", Value2 = 0.35, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Attacker", EffectName = "trundle_r_grow.troy", Flags = 0, EffectIDVar = "Grow", TargetObjectVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      { Function = BBMath, Params = { Src1Var = "Share", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Value = 0.04, DestVar = "Share", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Share", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Value = 0.36, DestVar = "Share", DestVarTable = "InstanceVars", MathOp = MO_MIN } },
    } },
  } },
}

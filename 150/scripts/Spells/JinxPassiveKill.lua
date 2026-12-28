-- NOT RETAIL: written for Amberline (150/scripts/README.md). Get Excited!: 175 percent of movement speed, less every quarter of a second,
-- gone after 4 s. The wiki of October 2013 measured (soft caps undone) 78 percent left at 1 s, 30 at 2 s and 9 at 3 s; the way she covers
-- in the 3.12 replays gives about 76, 40 and 11. The square of the time left (98, 44, 11) is the simplest curve near both; the exact one is
-- not known.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "InstanceVars", SrcValue = 1.75 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Passive_Buff_OnKill.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Age", Src1Value = 0, Src2Value = 4, DestVar = "Left", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Left", Src2Value = 0, DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "Speed",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Speed", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1.75, DestVar = "Speed",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
}

-- NOT RETAIL. The Twisted Treeline's speed bonus, given in 3.12 by the health relic (TT_RelicAura). Tooltip
-- game_buff_tooltip_TT_SpeedShrine_Buff: "[client text]" It fades evenly to nothing
-- over its 5 seconds: "20% bonus movement speed that decays over 5 seconds" (LoL wiki, page Ghost Relic, undated).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "SpeedMod", DestVarTable = "InstanceVars", SrcValue = 0.2 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastFade", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "SpeedMod", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.02, DestVar = "SpeedMod", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "SpeedMod", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0, DestVar = "SpeedMod", DestVarTable = "InstanceVars", MathOp = MO_MAX } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", DeltaVar = "SpeedMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
}

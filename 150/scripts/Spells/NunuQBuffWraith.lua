-- NOT RETAIL: written by hand (the client ships this script without code). Consume: a wraith gives 15% movement speed for 3 seconds each time Nunu kills a unit (V3.7).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "FastUntil", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnKillBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 3, DestVar = "FastUntil", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "FastUntil", Src2VarTable = "InstanceVars", CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0.15 } },
  } },
}

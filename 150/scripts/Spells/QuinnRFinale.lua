-- NOT RETAIL: written for Amberline (150/scripts/README.md). Skystrike: CharScriptQuinn ends QuinnRtimeout, which strikes. Not in the first
-- second (patch notes, V3.06), though the slot shows no cooldown (Riot).
CanCastBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = true } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "QuinnFormAt", Src2VarTable = "CharVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 1, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Done", SrcValue = 1 } },
}

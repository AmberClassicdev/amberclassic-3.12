-- NOT RETAIL. OdinSpeedShrineBuff (1.0.0.132 script): twice the speed for its first three statistics passes. 3.11 replays: 0.77 s; the script's own
-- counter ran ahead here, so the time is read instead.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetTime, Params = { DestVar = "Start312", DestVarTable = "InstanceVars" } },
  } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIf", Where = { Src1Var = "MassiveBoostOverseer" }, Count = 1, Before = {
    { Function = BBGetTime, Params = { DestVar = "Now312" } },
    { Function = BBMath, Params = { Src1Var = "Now312", Src1Value = 0, Src2Var = "Start312", Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Age312", MathOp = MO_SUBTRACT } },
    { Function = BBSetVarInTable, Params = { DestVar = "MassiveBoostOverseer", DestVarTable = "InstanceVars", SrcValue = 1 } },
    { Function = BBIf, Params = { Src1Var = "Age312", Value2 = 0.7, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "MassiveBoostOverseer", DestVarTable = "InstanceVars", SrcValue = 4 } },
    } },
  } },
}

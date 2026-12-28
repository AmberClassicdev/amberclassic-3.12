-- NOT RETAIL: written for Amberline (150/scripts/README.md). Flay's clip: Riot unlocks it 0.10 s after the cast, then, with a blend, at
-- 0.49 s (every cast).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Freed", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Freed", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.09, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Freed", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = false } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.48, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
}

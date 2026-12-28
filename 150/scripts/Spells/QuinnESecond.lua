-- NOT RETAIL: written for Amberline (150/scripts/README.md). Quinn on her leap back: 0.38 to 0.42 s (Riot), and she attacks again.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.38, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}

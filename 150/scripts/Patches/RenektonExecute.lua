-- NOT RETAIL. Patch notes V3.03: the first hit can critically strike, the others cannot.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "HitResult", Value2 = HIT_Critical }, Count = 1, Blocks = {} },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, Count = 1, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Normal } },
  } },
}

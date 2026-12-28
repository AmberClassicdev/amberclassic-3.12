-- NOT RETAIL: written for Amberline (150/scripts/README.md). The passive's icon: @f1@ is its percentage at Zed's level.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "HeroLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Percent", SrcValue = 6 } },
  { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 7, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Percent", SrcValue = 8 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 17, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Percent", SrcValue = 10 } },
  } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Percent" } },
}

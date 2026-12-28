-- NOT RETAIL: written for Amberline (150/scripts/README.md). Nami's run: Run2 from 450 of movement speed. Riot (steady speeds without a
-- slow): 614 s at 450 with it, 685 s at 439 without, a haste changes nothing; the exact step, between the two, is not known. The client's
-- script of Nami preloads NamiRunSpeed, an empty stub; the clip is changed only when its step changes (the layout of SejuaniRunSpeed,
-- 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "MS", Value2 = 450, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Step", Src2Var = "RunStep", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcVar = "Step" } },
    { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run2", OwnerVar = "Owner" } },
    } },
  } },
}

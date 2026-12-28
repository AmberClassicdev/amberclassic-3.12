-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zed's run. The name is ours, Riot's is not in the client. Riot (3.11 and 3.12
-- replays, steady speeds): Run_Slow with a buff of the type Slow whatever the speed (286 s of 301), else Run_Haste with one of the type
-- Haste from 390 (Run_Fast at 369), else Run_Fast from 390 (381 without it for 116 s; the exact step, between the two, is not known). The
-- client has no clip Run_Slow and Riot sends the name all the same. In the replays Run is sometimes the plain one again after Death Mark
-- until the next step (35 times of 61): the rule is not known, not written. the clip is changed only when its step changes (the layout of
-- SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "MS", Value2 = 390, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Haste }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
    { Function = BBIf, Params = { Src1Var = "MS", Value2 = 390, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 3 } },
    } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Slow }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 4 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Step", Src2Var = "RunStep", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcVar = "Step" } },
    { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Fast", OwnerVar = "Owner" } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Haste", OwnerVar = "Owner" } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Slow", OwnerVar = "Owner" } },
    } },
  } },
}

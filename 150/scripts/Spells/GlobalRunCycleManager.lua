-- NOT RETAIL: written for Amberline (150/scripts/README.md). The run of Lissandra, Quinn, Thresh and Zac. The client's scripts of three of
-- them preload GlobalRunCycleManager, an empty stub; Quinn's does not and her replays show the same steps. Riot (3.11 and 3.12 replays,
-- steady speeds without a slow): Run_Fast from 370 (Lissandra 370 with it for 3585 s, 350 without; Thresh 380 with, 362 without for 692 s;
-- Zac 380 with, 360 without; Quinn 376 with, 369 without: the step is between 369 and 370 if it is the same for the four). A buff of the
-- type Haste gives Run_Fast below that too (Lissandra 351, Quinn 375) and Run_Haste from about 400 (the slowest 400 and 403; the exact step
-- is not known; Thresh: never seen). the clip is changed only when its step changes (the layout of SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "MS", Value2 = 370, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
  } },
  { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Haste }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
    { Function = BBIf, Params = { Src1Var = "MS", Value2 = 400, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 3 } },
    } },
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
  } },
}

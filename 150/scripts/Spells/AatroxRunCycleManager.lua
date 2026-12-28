-- NOT RETAIL: written for Amberline (150/scripts/README.md). Aatrox's run: Run2 from 390 of movement speed, Run_Haste with a buff of the
-- type Haste from 400. Riot (3.11 replays, steady speeds without a slow): 2030 s at 390 with Run2, 458 s at 381 without; 402 the slowest
-- with Run_Haste; the exact steps are not known. Massacre has its own clip (AatroxR). The client's script of Aatrox preloads
-- AatroxRunCycleManager, an empty stub; the clip is changed only when its step changes (the layout of SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "AatroxR" }, SubBlocks = {
    { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
    { Function = BBIf, Params = { Src1Var = "MS", Value2 = 390, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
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
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run2", OwnerVar = "Owner" } },
      } },
      { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Haste", OwnerVar = "Owner" } },
      } },
    } },
  } },
}

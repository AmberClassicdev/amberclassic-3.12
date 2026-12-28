-- NOT RETAIL: written for Amberline (150/scripts/README.md). Jinx's run: Run_Haste during Get Excited!, else Run_Fast from 370 of movement
-- speed, kept down to 350 (Riot, steady speeds without a slow: 2202 s at 370 with it, 1115 s at 350 without, but 516 s at 350 with it after
-- a faster run; 325 always without). With the rocket launcher the same steps have the clips R_ (at 370 Riot mostly keeps R_Run, 384 s of
-- 410, and R_Run_Fast is steady from 381: 381 is the step then). The client's script of Jinx preloads JinxRunCycleManager, an empty stub;
-- the clip is changed only when its step changes (the layout of SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Fast", SrcValue = 370 } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Fast", SrcValue = 381 } },
  } },
  { Function = BBIf, Params = { Src1Var = "MS", Src2Var = "Fast", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "MS", Value2 = 350, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
    } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JinxPassiveKill" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 3 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Step", Src2Var = "RunStep", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcVar = "Step" } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run", OwnerVar = "Owner" } },
      } },
      { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run_Fast", OwnerVar = "Owner" } },
      } },
      { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "R_Run_Haste", OwnerVar = "Owner" } },
      } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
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
  } },
}

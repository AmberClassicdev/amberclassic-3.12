-- NOT RETAIL: written for Amberline (150/scripts/README.md). Lucian's run: Run_Fast from 375 of movement speed (Riot: 491 s at 375 with it,
-- 10 s at 374.2 without), Run_Haste with a buff of the type Haste from 480 (still Run_Fast at 461 for 47 s; the exact step, between the
-- two, is not known). Relentless Pursuit and The Culling have their own clips; after The Culling Run is the plain one until the next step
-- (Riot: 29 times of 29). The client's script of Lucian preloads LucianRunCycleManager, an empty stub; the clip is changed only when its
-- step changes (the layout of SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "LucianR" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "LucianE" }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
      { Function = BBIf, Params = { Src1Var = "MS", Value2 = 375, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
      } },
      { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Haste }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "MS", Value2 = 480, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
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
    } },
  } },
}

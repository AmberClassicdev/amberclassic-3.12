-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vi's run: Run2 from 370 of movement speed. Riot (steady speeds without a
-- slow): 1381 s at 375 with it, 285 s at 366 without; the exact step, between the two, is not known. The charge of Vault Breaker and
-- Assault and Battery have their own clips; after the first the clip of the step comes back in the same frame, after the second Run is the
-- plain one until the next step (Riot). The client's script of Vi preloads ViRunCycleManager, an empty stub; the clip is changed only when
-- its step changes (the layout of SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  -- ViE's other clip, 6 s after the cast (Riot: 5.99 to 6.21).
  { Function = BBIf, Params = { Src1Var = "OtherPunch", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "OtherPunch", Src2VarTable = "CharVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OwnerVar = "Owner" } },
      { Function = BBSetVarInTable, Params = { DestVar = "OtherPunch", DestVarTable = "CharVars", SrcValue = 0 } },
    } },
  } },
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ViR" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ViQ" }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
      { Function = BBIf, Params = { Src1Var = "MS", Value2 = 370, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Step", Src2Var = "RunStep", Src2VarTable = "CharVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcVar = "Step" } },
        { Function = BBIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run", OwnerVar = "Owner" } },
        } },
        { Function = BBElseIf, Params = { Src1Var = "RunStep", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run2", OwnerVar = "Owner" } },
        } },
      } },
    } },
  } },
}

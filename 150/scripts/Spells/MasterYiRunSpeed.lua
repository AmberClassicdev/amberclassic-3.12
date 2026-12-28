-- NOT RETAIL: written for Amberline (150/scripts/README.md). Master Yi's run outside Highlander, which has its own (Highlander.lua). The name is ours,
-- Riot's is not in the client. 3.12 replays (2 games, 4608 s of steady speeds): Run_Fast from 400 (400 with it for 102 s, 419 for 1183 s), the plain
-- one below (399 for 366 s). The clip is changed only when its step changes (the layout of SejuaniRunSpeed, 1.0.0.132).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "InstanceVars", SrcValue = 1 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "Highlander" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "InstanceVars", SrcValue = 1 } }, -- its end gives the plain run back
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "MS" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 1 } },
    { Function = BBIf, Params = { Src1Var = "MS", Value2 = 400, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Step", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Step", Src2Var = "RunStep", Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "InstanceVars", SrcVar = "Step" } },
      { Function = BBIf, Params = { Src1Var = "Step", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Fast", OwnerVar = "Owner" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
      } },
    } },
  } },
}

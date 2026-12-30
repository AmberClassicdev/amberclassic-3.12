-- NOT RETAIL: written for Amberline (150/scripts/README.md). Relentless Pursuit (E) is played by CharScriptLucian in the frame of the cast
-- (Riot). The buff of the same name is the dash. He keeps his facing during it (replays of 3.11 to 3.13: every dash sent so).
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Done", SrcValue = 1 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR" }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell3_ult", OwnerVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
  } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR" }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell4", OwnerVar = "Owner" } },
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
}

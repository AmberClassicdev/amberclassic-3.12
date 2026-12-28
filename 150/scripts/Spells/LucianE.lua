-- NOT RETAIL: written for Amberline (150/scripts/README.md). Relentless Pursuit (E) is played by CharScriptLucian in the frame of the cast
-- (Riot). The buff of the same name is the dash.
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Done", SrcValue = 1 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR" }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell4", OwnerVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  } },
}

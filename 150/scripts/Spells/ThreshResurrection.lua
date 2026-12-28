-- NOT RETAIL: written for Amberline (150/scripts/README.md). Thresh stands up with the clip Respawn at the fountain. Riot: 22 returns, up
-- to 5.0 to 5.3 s, less when he walked off first. The client's stub has the name.
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Respawn", OwnerVar = "Owner" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "Moving", Status = IsMoving } },
  { Function = BBIf, Params = { Src1Var = "Moving", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshResurrection",
        ResetDuration = 0 } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
}

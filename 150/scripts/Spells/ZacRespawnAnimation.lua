-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zac stands up with the clip Respawn at the fountain. Riot: 17 returns, 0.3 to
-- 1.9 s, always ended by his first step; the 5 s are those of Thresh. The client's stub has the name.
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Respawn", OwnerVar = "Owner" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStatus, Params = { TargetVar = "Owner", DestVar = "Moving", Status = IsMoving } },
  { Function = BBIf, Params = { Src1Var = "Moving", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRespawnAnimation",
        ResetDuration = 0 } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
}

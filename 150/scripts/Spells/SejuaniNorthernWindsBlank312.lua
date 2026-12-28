-- NOT RETAIL: written for Amberline (150/scripts/README.md). 1.03 s after the flail's buff the server plays "blank" and gives her critical strike
-- its own clip back (3.11 and 3.12 replays, 143 of 144 flails she outlived).
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "blank", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
        Lock = false } },
  } },
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "SejuaniNorthernWinds" }, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Crit", OwnerVar = "Owner" } },
  } },
}

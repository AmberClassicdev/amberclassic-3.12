-- NOT RETAIL: written for Amberline (150/scripts/README.md). The flail runs out half a second after its last effect (Riot stops the clip
-- 0.5 to 0.65 s after the buff).
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "SejuaniNorthernWinds" }, SubBlocks = {
    { Function = BBStopCurrentOverrideAnimation, Params = { TargetVar = "Owner", AnimationName = "Flail_Loop2", Blend = false } },
  } },
}

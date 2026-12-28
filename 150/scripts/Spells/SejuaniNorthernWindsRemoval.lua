-- NOT RETAIL: written for Amberline (150/scripts/README.md). Flail of the Northern Winds cast again: she starts swinging at once (tooltip;
-- in no replay).
SelfExecuteBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniNorthernWindsEnrage",
      ResetDuration = 0 } },
}

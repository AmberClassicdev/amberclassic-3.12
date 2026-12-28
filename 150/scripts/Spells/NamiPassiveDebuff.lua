-- NOT RETAIL: written for Amberline (150/scripts/README.md). Surging Tides: 40 movement speed for 1.5 s (wiki, October 2013; Riot sent 1.5
-- s).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 40 } },
}

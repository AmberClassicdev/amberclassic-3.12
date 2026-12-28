-- NOT RETAIL: written for Amberline (150/scripts/README.md). The charge's 15 percent slow. It goes with this 4 s buff, before the charge
-- itself ends (six 3.11 and 3.12 replays with Vi, 8 charges not let go: the buff ends after 4.01 to 4.17 s and the speed is back after 4.36
-- to 4.48 s, in 6 of the 8 a quarter second before ViQ ends).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = -0.15 } },
}

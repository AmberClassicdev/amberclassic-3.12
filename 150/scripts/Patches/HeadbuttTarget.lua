-- NOT RETAIL. HeadbuttTarget (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: every champion pushed over open ground flies 624 to 628 units at 1 465 to 1 473, whatever its radius (replays of 3.11), so the push counts
-- from the distance of the two centres.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBDistanceBetweenObjects", Where = { DestVar = "Distance" }, Count = 1, Blocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "AwayPos" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "AwayPos", DestVar = "Distance" } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMoveAway", Count = 1, Set = { Speed = 1467, Distance = 626 } },
}

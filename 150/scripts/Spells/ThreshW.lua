-- NOT RETAIL: written for Amberline (150/scripts/README.md). Dark Passage (W), 3.12.0.258. The lantern (ThreshLantern) stands at the point
-- 0.46 s after the cast and for 6 s (Riot, 87 throws), or until Thresh dies (Riot, 9 of 9). It gives each allied champion that comes within
-- CastRadius of it, Thresh too, one shield of Effect1 (+ Coefficient x ability power) for 4 s.
SelfExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
      Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", BuffNameFilter = "ThreshWMarker", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ThreshWMarker", ResetDuration = 0 } },
  } },
}

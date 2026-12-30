-- NOT RETAIL. XenZhaoKnockup (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the unit goes straight up: 20 units at 25, gravity 20 (replays of 3.11; 80 units at 100 in the 1.0.0.132 script),
-- and keeps its facing (76 knock-ups of the replays).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBGetRandomPointInAreaUnit", Count = 1, Set = { Radius = 20, InnerRadius = 20 } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { Speed = 25, IdealDistance = 20, MovementOrdersFacing = KEEP_CURRENT_FACING } },
}

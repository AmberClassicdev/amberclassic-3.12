-- NOT RETAIL. RuptureLaunch (1.0.0.132 script). 3.12 replays, 48 units: the unit keeps its facing in the air (10 units at 10, gravity 20, as shipped).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { MovementOrdersFacing = KEEP_CURRENT_FACING } },
}

-- NOT RETAIL. MonkeyKingSpinKnockup (1.0.0.132 script): the unit knocked up by Cyclone keeps its facing in 3.12 (27 of 27 in the 3.11 to 3.13 replays).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { MovementOrdersFacing = KEEP_CURRENT_FACING } },
}

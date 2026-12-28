-- NOT RETAIL. RivenFeint, Valor (1.0.0.132 script), whose dash stops at the first wall. 3.11 and 3.12 replays: when the point 250 ahead is free she
-- reaches it across the terrain between (9 of 11, up to 150 units of wall); when it is blocked she stops at the wall or takes a shorter step.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMove", Count = 1, Set = { Riot312FreeEndCrosses = true } },
}

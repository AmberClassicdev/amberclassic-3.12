-- NOT RETAIL. VayneTumble (1.0.0.132 script), whose roll stops at the first wall. 3.11 and 3.12 replays: when the point 300 ahead is free she reaches it
-- across the terrain between (11 full rolls, up to 60 units of wall). Behind thicker walls some rolls end on a nearer point, by a rule that
-- is not known; when the point is blocked she stops at the wall or takes a shorter roll.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMove", Count = 1, Set = { Riot312FreeEndCrosses = true } },
}

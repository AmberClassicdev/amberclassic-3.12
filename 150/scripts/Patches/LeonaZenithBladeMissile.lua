-- NOT RETAIL. The root lasts 0.3 seconds (3.12 replays, 39 of 39).
Patches = {
  { Global = "SpellOnMissileEndBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "LeonaZenithBladeRoot" }, Count = 1, Set = { Duration = 0.3 } },
}

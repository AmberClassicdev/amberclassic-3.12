-- NOT RETAIL. Patch notes V3.9: the matter lands after 1.25 seconds.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 1.2 }, Count = 1, Set = { Duration = 1.25 } },
}

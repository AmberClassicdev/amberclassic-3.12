-- NOT RETAIL. MissFortuneBulletSound lasts 2.25 seconds (3.12 replays, 16 of 16).
Patches = {
  { Global = "CharOnSpellCastBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortuneBulletSound" }, Count = 1, Set = { Duration = 2.25 } },
}

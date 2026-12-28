-- NOT RETAIL. MissFortuneBulletSound lasts 2.25 seconds (3.12 replays, 16 of 16).
Patches = {
  -- MissFortunePassive is hidden from the buff bar (3.12 replays, 2 of 2).
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortunePassive" }, Count = 1, Set = { IsHiddenOnClient = true } },
  { Global = "CharOnSpellCastBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MissFortuneBulletSound" }, Count = 1, Set = { Duration = 2.25 } },
}

-- NOT RETAIL. The slow is MissFortuneScattershotSlow, 0.3 seconds renewed every 0.25 (patch notes V3.8, 3.12 replays).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Slow" }, Count = 1, Set = { BuffName = "MissFortuneScattershotSlow", BuffAddType = BUFF_REPLACE_EXISTING, MaxStack = 1, Duration = 0.3 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Slow" }, Count = 1, Set = { BuffName = "MissFortuneScattershotSlow", BuffAddType = BUFF_REPLACE_EXISTING, MaxStack = 1, Duration = 0.3 } },
}

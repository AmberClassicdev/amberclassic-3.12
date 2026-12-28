-- NOT RETAIL. CaitlynHeadshotCount (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the ready Headshot is an Aura (706 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "CaitlynHeadshot" }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

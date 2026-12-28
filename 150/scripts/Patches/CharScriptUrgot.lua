-- NOT RETAIL. CharScriptUrgot (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: Zaun-Touched Bolt Augmenter is a Shred (332 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "CharOnHitUnitBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "UrgotEntropyPassive" }, Count = 1, Set = { BuffType = BUFF_Shred } },
}

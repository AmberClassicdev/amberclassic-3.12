-- NOT RETAIL. Headbutt (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the push is a Knockback of 0.75 s (15 adds in the replays of 3.11).
Patches = {
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "HeadbuttTarget" }, Count = 1, Set = { BuffType = BUFF_Knockback, Duration = 0.75 } },
}

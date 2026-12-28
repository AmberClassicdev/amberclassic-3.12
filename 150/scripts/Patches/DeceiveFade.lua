-- NOT RETAIL. DeceiveFade (1.0.0.132 script): the critical strike kept after Deceive (DeceiveCritBonus, 10 s) is not told to the clients in 3.12 (0 add
-- in the 3.11 to 3.13 replays, 44 Deceives).
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "DeceiveCritBonus" }, Count = 1, Set = { BuffType = BUFF_Internal } },
}

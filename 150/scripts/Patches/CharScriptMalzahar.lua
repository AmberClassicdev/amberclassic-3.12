-- NOT RETAIL. The type of AlZaharVoidlingDetonation in the 3.12 replays is Aura (3 adds measured).
Patches = {
  { Global = "CharOnActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AlZaharVoidlingDetonation", BuffType = BUFF_Internal }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

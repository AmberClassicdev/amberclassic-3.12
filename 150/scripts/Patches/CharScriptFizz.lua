-- NOT RETAIL. The type of FizzPassiveDisplayIcon in the 3.12 replays is Aura (2 adds measured).
Patches = {
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "FizzPassiveDisplayIcon", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

-- NOT RETAIL. The type of FizzPassiveDisplayIcon in the 3.12 replays is Aura (2 adds measured).
-- They are hidden from the buff bar (2 of 2).
Patches = {
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "FizzPassiveDisplayIcon", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura, IsHiddenOnClient = true } },
}

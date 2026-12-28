-- NOT RETAIL. The type of NetherBlade in the 3.12 replays is Aura (15 adds measured).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "NetherBlade", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

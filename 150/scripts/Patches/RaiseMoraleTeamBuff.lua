-- NOT RETAIL. The type of RaiseMorale in the 3.12 replays is Aura (66 adds measured).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RaiseMorale", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

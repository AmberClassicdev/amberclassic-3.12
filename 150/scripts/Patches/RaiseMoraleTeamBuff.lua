-- NOT RETAIL. The type of RaiseMorale in the 3.12 replays is Aura (66 adds measured).
-- They are hidden from the buff bar (66 of 66).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RaiseMorale", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura, IsHiddenOnClient = true } },
}

-- NOT RETAIL. The type of NetherBlade in the 3.12 replays is Aura (15 adds measured).
-- They are hidden from the buff bar (15 of 15).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "NetherBlade", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura, IsHiddenOnClient = true } },
}

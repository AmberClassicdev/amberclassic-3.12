-- NOT RETAIL. CharScriptGangplank (1.0.0.132 character script). The icon that shows Remove Scurvy is ready: the 1.0.0.150 stub preloads
-- RemoveScurvy where the 132 one preloads PirateScurvy, and Riot's 1.0.0.151 server (4 games with Gangplank) adds a buff named RemoveScurvy,
-- type CombatEnchancer, 25 000 s, on him at the start and when the spell comes back, and removes it with the cast (Patches/RemoveScurvy.lua).
-- The type of RaiseMorale in the 3.12 replays is Aura (66 adds measured).
-- They are hidden from the buff bar (66 of 66).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "PirateScurvy" }, Count = 2,
    Set = { BuffName = "RemoveScurvy", BuffType = BUFF_CombatEnchancer } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RaiseMorale", BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_Aura, IsHiddenOnClient = true } },
}

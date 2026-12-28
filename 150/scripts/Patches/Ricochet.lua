-- NOT RETAIL. Ricochet (W) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The cooldown put on the slot is the one of the spell data, by rank (patch notes V3.02: "Fixed a bug where the cooldown on earlier ranks
-- was longer than intended").
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "SpellCooldown" }, Count = 1,
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "SpellCooldown", DestVarTable = "NextBuffVars", DataField = "Cooldown", DataFieldByLevel = true, SpellName = "Ricochet" } } },
}

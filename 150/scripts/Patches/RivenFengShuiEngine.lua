-- NOT RETAIL. RivenFengShuiEngine, Blade of the Exile (R) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- The cooldown put on the slot is the one of the spell data, by rank (patch notes V1.0.0.154: cooldown increased).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCD" }, Count = 1,
    Block = { Function = BBGetSpellEffect, Params = { DestVar = "BaseCD", DataField = "Cooldown", DataFieldByLevel = true, SpellName = "RivenFengShuiEngine" } } },
}

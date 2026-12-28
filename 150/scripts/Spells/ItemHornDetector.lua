-- NOT RETAIL. Guardian's Horn (Items/2051.lua): the mark on an enemy champion near the holder; each of their spells takes a second off the
-- horn.
BuffOnSpellCastBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DoesntTriggerSpellCasts", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Holder" } },
    { Function = BBSetItemCooldown312, Params = { OwnerVar = "Holder", SpellName = "ItemHorn", Src = -1, Relative = true } },
  } },
}

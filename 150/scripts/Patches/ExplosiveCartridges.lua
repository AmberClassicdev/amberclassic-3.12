-- NOT RETAIL. ExplosiveCartridges (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; heimer_cleave on each unit, 195 in the 3.12 replays.
Patches = {
  { Global = "BuffOnSpellHitBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TiamatMelee_itm.troy" }, Count = 1, Set = { EffectName = "heimer_cleave.troy" } },
}

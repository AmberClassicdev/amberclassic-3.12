-- NOT RETAIL. SkarnerFractureMissile (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; skarner_fracture_heal for the heal (no 3.12 replay has Skarner).
Patches = {
  { Global = "BuffOnTakeDamageBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "galio_bulwark_heal.troy" }, Count = 1, Set = { EffectName = "skarner_fracture_heal.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "galio_bulwark_heal.troy" }, Count = 1, Set = { EffectName = "skarner_fracture_heal.troy" } },
}

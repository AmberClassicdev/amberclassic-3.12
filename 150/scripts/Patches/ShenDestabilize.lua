-- NOT RETAIL. ShenDestabilize (1.0.0.132 script) with the effects of 3.12.
-- 3.12: globallifesteal_buf replaces EternalThirst_buf, which the 3.12 client no longer has (the 3.12 file preloads it).
Patches = {
  { Global = "BuffOnTakeDamageBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "EternalThirst_buf.troy" }, Count = 1, Set = { EffectName = "globallifesteal_buf.troy" } },
}

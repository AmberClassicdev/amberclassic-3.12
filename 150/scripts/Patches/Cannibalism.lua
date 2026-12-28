-- NOT RETAIL. Cannibalism (1.0.0.132 script) with the effects of 3.12.
-- globallifesteal_buf replaces EternalThirst_buf, which the 3.12 client no longer has (1870 in the 3.12 replays).
Patches = {
  { Global = "BuffOnPreDealDamageBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "EternalThirst_buf.troy" }, Count = 2, Set = { EffectName = "globallifesteal_buf.troy" } },
}

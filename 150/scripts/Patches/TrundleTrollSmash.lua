-- NOT RETAIL. TrundleTrollSmash (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; the only effects the 3.12 file preloads for these creates. Not seen in a replay (no 3.12 replay of the champion with this spell).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Trundle_TrollSmash_buf.troy" }, Count = 1, Set = { EffectName = "trundle_q_trollsmash_buf.troy" } },
}

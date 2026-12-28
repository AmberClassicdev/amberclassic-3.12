-- NOT RETAIL. BlindMonkQOne (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from a replay of 3.11: skin 5 has leesin_skin05_q_tar_sound on the unit hit in place of blindMonk_Q_tar (33 hits, none with
-- blindMonk_Q_tar).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "blindMonk_Q_tar.troy" }, Count = 3, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "leesin_skin05_q_tar_sound.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

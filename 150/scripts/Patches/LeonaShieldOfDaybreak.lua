-- NOT RETAIL. LeonaShieldOfDaybreak (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: skin 4 has its own light, on the middle of the shield (one cast seen).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Leona_ShieldOfDaybreak_cas.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "leona_shieldofdaybreak_cas_skin04.troy", BoneName = "BUFFBONE_CSTM_SHIELD_MID" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

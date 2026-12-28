-- NOT RETAIL. DangerZone (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: skin 6 leaves corki_skin06_w_cas in place of the plain trail (81, one game).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "corki_valkrie_impact_cas.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "corki_skin06_w_cas.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

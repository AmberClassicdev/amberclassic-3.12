-- NOT RETAIL. VolibearRChain (1.0.0.132 script) with the effect of 3.12: a bounce leaves from C_BUFFBONE_GLB_HEAD_LOC (173 of 173 in the 3.12 replays);
-- the first bolt, from Volibear, keeps "head" (97 of 97).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "volibear_R_chain_lighting_01.troy" }, Count = 2,
    Set = { BoneName = "C_BUFFBONE_GLB_HEAD_LOC" } },
}

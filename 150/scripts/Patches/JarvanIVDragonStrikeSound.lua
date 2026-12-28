-- NOT RETAIL. JarvanIVDragonStrikeSound (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; the lubu ones are those of skin 5. 34 in the 3.12 replays. The skin comes from JarvanIVDragonStrike.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "JarvanDemacianStandard_flag_hit.troy" }, Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "JarvanSkin", Src1VarTable = "InstanceVars", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "jarvan_lubu_demacianstandard_flag_hit_sound.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

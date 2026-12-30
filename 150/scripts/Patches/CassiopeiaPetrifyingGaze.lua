-- NOT RETAIL. CassiopeiaPetrifyingGaze (1.0.0.132 script) with the effects of 3.12.
-- 3.12: Jade Fang Cassiopeia (skin 4) turns to stone and back with effects of her own, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TurnToStone.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "turntostonejade.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TurnBack.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "turnbackjade.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

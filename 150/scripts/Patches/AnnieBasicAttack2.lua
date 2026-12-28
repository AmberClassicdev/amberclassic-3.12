-- NOT RETAIL. AnnieBasicAttack2 (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; annie_basicattack_tar on each target, 160 times in the 3.12 replays (skins 2, 5 and 9 not seen).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "AnnieBasicAttack_tar.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "annie_skin02_basicattack_tar.troy" } } } },
    { Function = BBElseIf, Params = { Src1Var = "Skin312", Value2 = 9, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "annie_skin09_basicattack_tar.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched", Set = { EffectName = "annie_basicattack_tar.troy" } } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "AnnieBasicAttack_tar_frost.troy" }, Count = 1, Set = { EffectName = "annie_skin05_basicattack_tar.troy" } },
}

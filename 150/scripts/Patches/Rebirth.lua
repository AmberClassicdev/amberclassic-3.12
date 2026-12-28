-- NOT RETAIL. Rebirth (Anivia's passive, 1.0.0.132 script): the 240 s wait is a BUFF_Aura on Riot's 1.0.0.150/151 servers (6 of 6 adds), where the
-- 132 script adds a BUFF_CombatEnchancer.
-- 3.12 effects: the names are those the 3.12 file preloads; Blackfrost Anivia (skin 5) hatches with blackiceaniviarebirth_cas (3.12 replay).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RebirthCooldown" }, Set = { BuffType = BUFF_Aura } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Rebirth_cas.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "blackiceaniviarebirth_cas.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

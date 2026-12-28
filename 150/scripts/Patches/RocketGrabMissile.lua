-- NOT RETAIL. The type of RocketGrab2 in the 3.12 replays is Knockback (22 adds measured).
-- 3.12: iBlitzcrank (skin 6) has his own returning fist, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RocketGrab2", BuffType = BUFF_Stun }, Count = 3, Set = { BuffType = BUFF_Knockback } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "FistReturn_mis.troy" }, Count = 3, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 6, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "fistreturn_iblitz_mis.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

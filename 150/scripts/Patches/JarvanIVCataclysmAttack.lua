-- NOT RETAIL. JarvanIVCataclysmAttack (1.0.0.132 script, which still runs on 1.0.0.150) with the gameplay globals of the 1.0.0.150 release's own stub of
-- this script: PersistsThroughDeath = true. The stub ships no code, but it does set these, and the 1.0.0.132 script does not.
-- 3.12 effects: the names are those the 3.12 file preloads; the lubu ones are those of skin 5. 36 in the 3.12 replays.
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "JarvanWallCrumble.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "jarvanwallcrumble_lubu.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

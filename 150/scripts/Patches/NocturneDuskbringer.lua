-- NOT RETAIL. NocturneDuskbringer (1.0.0.132 script) with the effects of Eternum Nocturne (skin 5, mesh Nocturne_cyber_templar).
-- 3.12: the stub of the spell preloads the skin's own effect beside the base one, which it replaces for that skin, as Riot's server does for the skins seen
-- in the replays. Read from the 3.12 client (names of the effects and of the skin's mesh); this skin is in no replay.
-- 3.12: the attack damage of the trail does not count in the hit (hits on champions in five matches from 3.11 to 3.13, even where the trail was already
-- in his stats; the wiki says the same of the spell).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBGetStat", Where = { DestVar = "PhysPreMod" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetBuffAttackDamage312, Params = { TargetVar = "Owner", BuffName = "NocturneDuskbringerHaste", DestVar = "TrailDamage312" } },
    { Function = BBMath, Params = { Src1Var = "PhysPreMod", Src2Var = "TrailDamage312", DestVar = "PhysPreMod", MathOp = MO_SUBTRACT } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneDuskbringer_path_green.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "nocturne_cyber_duskbringer_path_green.troy", EffectNameForOtherTeam = "nocturne_cyber_duskbringer_path_red.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneDuskbringer_tar.troy" }, Count = 4, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "nocturne_cyber_duskbringer_tar.troy" } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

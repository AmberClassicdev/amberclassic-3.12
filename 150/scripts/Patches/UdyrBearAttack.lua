-- NOT RETAIL. UdyrBearAttack (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): its own mark on the stunned unit, and a sound on Udyr.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "udyr_bear_slam.troy" }, Count = 1, Blocks = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = "Matched", Set = { EffectName = "udyr_spirit_bear_slam.troy" } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spiritguard_audio_bearstunattack.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
    { Function = BBElse, Params = {}, SubBlocks = { { Function = "Matched" } } },
  } },
}

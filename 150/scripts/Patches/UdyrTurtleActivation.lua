-- NOT RETAIL. UdyrTurtleActivation (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; 18 in the 3.12 replays. The Spirit Guard ones (skin 3) are not placed: no replay shows them.
-- 3.12 effects of Spirit Guard Udyr (skin 3), from a replay of 3.11 (37f85301): a burst when the shield breaks.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TurtleStance.troy" }, Count = 1, Set = { EffectName = "udyr_turtlestance.troy" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "TurtleStance_buf.troy" }, Count = 1, Set = { EffectName = "udyr_turtlestance_buf.troy" } },
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffRemoveCurrent", Count = 1, Before = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spirit_turtlestance_shieldbreak.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}

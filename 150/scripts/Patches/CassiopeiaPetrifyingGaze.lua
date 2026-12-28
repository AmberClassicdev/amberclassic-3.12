-- NOT RETAIL. CassiopeiaPetrifyingGaze (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: a glow on her with each cast of Q and R (216, two games), and the gaze's own burst (12 of 12).
-- 3.12: Jade Fang Cassiopeia (skin 4) turns to stone and back with effects of her own, preloaded by the 3.12 stub beside the base one; read from the client, this skin is in no replay.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_castglow.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_petrify_cas.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "C_Buffbone_Glb_Layout_Loc", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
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

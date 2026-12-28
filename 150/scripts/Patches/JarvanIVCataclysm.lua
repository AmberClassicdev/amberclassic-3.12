-- NOT RETAIL. The type of GlobalWallPush in the 3.12 replays is Knockback (5 adds measured).
-- 3.12 effects: the names are those the 3.12 file preloads; the lubu ones are those of skin 5. The ground decal goes with every landing (3 of 3), bound to nothing.
Patches = {
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "GlobalWallPush", BuffType = BUFF_Internal }, Count = 1, Set = { BuffType = BUFF_Knockback } },
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "JarvanCataclysm_tar.troy" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", EffectName = "jarvaniv_lubu_wall_grnd_decal.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", PosVar = "CenterPos", FollowsGroundTilt = true, SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}

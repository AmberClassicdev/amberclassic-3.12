-- ViktorBasicAttack2, 3.12. NOT RETAIL: written for Amberline.
-- The 3.12 record no longer draws its after effect (HaveAfterEffect 1 in 150, 0 in 3.12) and the 3.12 file preloads viktorbasicattack_tar: the
-- 3.12 replays have it on the chest of every unit hit (219).
-- The engine has already dealt the swing's damage (BbHookRouter.RunBasicAttackScript), as for SorakaBasicAttack; the script only draws the burst.
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "viktorbasicattack_tar.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "viktorbasicattack_tar.troy" } },
}

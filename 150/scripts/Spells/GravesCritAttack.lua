-- GravesCritAttack, 3.12. NOT RETAIL: written for Amberline.
-- The 3.12 record no longer draws its hit effect (HaveHitEffect 1 in 150, 0 in 3.12) and the 3.12 file preloads graves_base_ba_tar_crit. No 3.12 replay shows
-- Graves: that it goes on the unit hit with no bone follows the other champions and is a choice.
-- The engine has already dealt the swing's damage (BbHookRouter.RunBasicAttackScript), as for SorakaBasicAttack; the script only draws the burst.
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "graves_base_ba_tar_crit.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "graves_base_ba_tar_crit.troy" } },
}

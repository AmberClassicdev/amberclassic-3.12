-- NOT RETAIL: written for Amberline (150/scripts/README.md). A unit pushed out of Vi's way: 350 to the side at 840 with gravity 10, about
-- 100 degrees off her run and the same way for every unit of a side (Riot, 33 pushes), Vi_R_Knockback_tar for half a second (Riot).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_Knockback_tar.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Attacker", TargetBoneName = "Bird_head", Flags = 0, EffectIDVar = "Fx",
      EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

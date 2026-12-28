-- NOT RETAIL: written for Amberline (150/scripts/README.md). The two effects of the charge (Riot).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_Channel_L.troy", BindObjectVar = "Owner", BoneName = "L_HAND",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_Channel_02.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
}

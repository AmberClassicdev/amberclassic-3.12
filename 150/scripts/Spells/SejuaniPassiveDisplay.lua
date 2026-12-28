-- NOT RETAIL: written for Amberline (150/scripts/README.md). Frost Armor's shield. A basic attack starts it again; an ability's hit removes
-- it and starts it again only when it applies Frost, so before Permafrost is learned such a hit leaves her without the effect (Riot).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_passive.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Nothing", Flags = 256, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_passive_self.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Nothing", Flags = 256, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
}

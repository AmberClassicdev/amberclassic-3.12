-- NOT RETAIL: written for Amberline (150/scripts/README.md). Iceborn is ready: her spells cost nothing (BBSetSpellsFree312: Riot sends no
-- cost packet for it).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetSpellsFree312, Params = { TargetVar = "Owner", State = true } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lissandra_Passive_Ready.troy", BindObjectVar = "Owner", BoneName = "Head",
      TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lissandra_Passive_Start.troy", BindObjectVar = "Owner", BoneName = "Head",
      TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetSpellsFree312, Params = { TargetVar = "Owner", State = false } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

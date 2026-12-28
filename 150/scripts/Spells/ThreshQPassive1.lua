-- NOT RETAIL: written for Amberline (150/scripts/README.md). Flay's passive, first stage. Its effect on the scythe goes on through stages 2
-- and 3 (Riot), so ThreshQPassive2 and 3 draw it again.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_SpinningScythe_PassiveRamp.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_CSTM_WEAPON_2", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fx0", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_SpinningScythe_PassiveRamp.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_CSTM_WEAPON_3", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_SpinningScythe_PassiveRamp.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_CSTM_WEAPON_4", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_SpinningScythe_PassiveRamp.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_CSTM_WEAPON_5", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx0", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars" } },
}

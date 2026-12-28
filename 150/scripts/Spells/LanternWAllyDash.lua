-- NOT RETAIL: written for Amberline (150/scripts/README.md). An ally on the way to Thresh with the lantern in hand (Riot: 2200, 75 past his
-- centre).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "LanternDashSound.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Lantern.troy", BindObjectVar = "Owner", BoneName = "L_HAND",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Lantern.troy", BindObjectVar = "Attacker",
      EffectNameForOtherTeam = "Thresh_Lantern_Red.troy", BoneName = "L_HAND", TargetObjectVar = "Attacker", TargetBoneName = "L_HAND",
      Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBMoveToUnit, Params = { UnitVar = "Owner", TargetVar = "Attacker", Speed = 2200, Gravity = 0, MoveBackBy = -75,
      MaxTrackDistance = 2200, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
}

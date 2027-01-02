-- NOT RETAIL: written for Amberline (150/scripts/README.md). The lantern's light in Thresh's hand once an ally has taken it. It stays until
-- the lantern's 6 s are over, not until the ally arrives (Riot, 3.11 to 3.13: 120 of 124 went out 5.9 to 6.3 s after the lantern stood).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_Lantern.troy", BindObjectVar = "Attacker",
      EffectNameForOtherTeam = "Thresh_Lantern_Red.troy", BoneName = "L_HAND", TargetObjectVar = "Attacker", TargetBoneName = "L_HAND",
      Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

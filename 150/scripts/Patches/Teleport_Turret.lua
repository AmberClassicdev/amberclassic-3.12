-- NOT RETAIL. Teleport_Turret (1.0.0.132 script: the turret a Teleport goes to). The 132 script draws nothing; the 3.12 release preloads
--   teleport_target_green and teleport_target_red here too. 3.12 replays: the pair is bound to the turret, with no target, for the channel (20
--   Teleports to a turret).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "teleport_target_green.troy", EffectNameForOtherTeam = "teleport_target_red.troy", BindObjectVar = "Owner", TargetObjectVar = "Nothing", Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "part", EffectIDVarTable = "InstanceVars" } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "part", EffectIDVarTable = "InstanceVars" } },
  } },
}

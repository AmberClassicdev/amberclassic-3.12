-- NOT RETAIL. The movement speed Blade of the Ruined King takes from its target (Spells/ItemSwordOfFeastAndFamine.lua). Riot's 3.12
-- replays: type 14, 3 seconds.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Stolen", RequiredVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "global_haste.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Stolen",
      DeltaVarTable = "InstanceVars" } },
}

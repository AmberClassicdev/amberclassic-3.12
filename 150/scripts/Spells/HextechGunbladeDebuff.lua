-- NOT RETAIL. The slow of Hextech Gunblade's active. Riot's 3.12 replays: type 10, 2 seconds.
CastingBreaksStealth = true
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PopupMessage1 = "game_floatingtext_Slowed"
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0,
      DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Global_Slow.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "SlowFx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0,
      DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "SlowFx", EffectIDVarTable = "InstanceVars" } },
}

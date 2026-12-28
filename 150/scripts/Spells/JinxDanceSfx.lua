-- NOT RETAIL: written for Amberline (150/scripts/README.md). The music of Mafia Jinx's dance. The effect holds a persistent sound (its
-- file: SoundPersistent, endless emitter), so it plays until the server takes it away: when she moves, attacks, casts, dies or is given
-- another emote. The buff's and the effect's names are the client's; what ends it is ours, no replay shows it.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "From", PositionVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "jinx_skin01_emote_dance_music_sound.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "From", PointVarTable = "InstanceVars",
      DestVar = "Moved" } },
  { Function = BBIf, Params = { Src1Var = "Moved", Value2 = 1, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
BuffOnPreAttackBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
BuffOnSpellCastBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

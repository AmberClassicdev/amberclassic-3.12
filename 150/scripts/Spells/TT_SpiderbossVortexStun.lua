-- NOT RETAIL. The reel of Vilemaw's Vortex (TT_SpiderbossVortex adds it; 1.0.0.150, the new Twisted Treeline): the unit is stunned and pulled
-- to Vilemaw under the web beam the stub preloads (tt_spider_webreel_beam.troy).
-- 3.12, measured in the 3.03 and 3.10 replays (15 champions): BuffAdd2 as a stun of 0.5 s that tenacity shortens (0.325 and 0.425 seen), over with the pull when that is
-- shorter (0.36 s); the pull (0x63) ends 98 to 102 from Vilemaw's centre at 798 to 847 with a gravity of 18 to 40, the facing kept, so it lasts 0.3 to 1.3 s and
-- can outlast the stun. Vilemaw then pushes the champion out (TT_SpiderbossApplicator).
-- Reconstruction: speed and gravity follow neither the distance nor the champion; they are drawn evenly, in 800 to 850 and in 15 to 40.
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "tt_spider_webreel_beam.troy", BindObjectVar = "Attacker", TargetObjectVar = "Owner", BoneName = "",
      Flags = 0, FOWTeam = TEAM_UNKNOWN, SpecificTeamOnly = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false, UseSpecificUnit = false, SpecificUnitOnlyVar = "Owner", EffectIDVar = "Beam", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanCast, TargetVar = "Owner", SrcValue = false } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "Centre" } },
  -- Each draw is the distance, evenly drawn, of a point of a ring around the unit.
  { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 850, InnerRadius = 800, ResultVar = "Draw" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { DestVar = "Speed", ObjectVar = "Owner", PointVar = "Draw" } },
  { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 40, InnerRadius = 15, ResultVar = "Draw" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { DestVar = "Gravity", ObjectVar = "Owner", PointVar = "Draw" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Centre", Speed = 0, SpeedVar = "Speed", Gravity = 0, GravityVar = "Gravity", MoveBackBy = 100,
      IdealDistance = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanCast, TargetVar = "Owner", SrcValue = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Beam", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetStatus, Params = { Status = SetCanCast, TargetVar = "Owner", SrcValue = true } },
}

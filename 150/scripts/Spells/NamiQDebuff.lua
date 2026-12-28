-- NOT RETAIL: written for Amberline (150/scripts/README.md). Held in the bubble. Riot sends the buff for 1.75 s and takes it off 1.4 s
-- after it began (106 of 143 holds, and none much longer), whatever the tooltip's 1.5 s (Effect2): that is done here. A hold already
-- shorter because of tenacity runs to its end. The unit is lifted: 10 at 3.7 with gravity 1 (Riot: 98 holds, 2.6 to 2.85 s of flight; the
-- direction is not known), and put down at the end by a step of 2 at 18 without gravity.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 250, TargetVar = "Owner", Duration = 1.5,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 10, OffsetAngle = 180, PositionVar = "Up" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Up", Speed = 3.7, Gravity = 1, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
      IdealDistance = 10 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 1.4, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetStunned } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_Q_pop.troy", BindObjectVar = "Owner",
      BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2, OffsetAngle = 0, PositionVar = "Down" } },
    { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Down", Speed = 18, Gravity = 0, MoveBackBy = 0,
        MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION,
        IdealDistance = 2 } },
  } },
}

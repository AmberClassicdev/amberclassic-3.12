-- NOT RETAIL: written for Amberline (150/scripts/README.md). Struck back down: 8 at 62 without gravity (Riot, 14 blows).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 8, OffsetAngle = 180, PositionVar = "Down" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Down", Speed = 62, Gravity = 0, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION,
      IdealDistance = 8 } },
}

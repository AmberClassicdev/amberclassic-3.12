-- NOT RETAIL: written for Amberline (150/scripts/README.md). The rise of the one she strikes: 8 back at 5.1 with gravity 7 (Riot, 13 blows:
-- 1.4 to 1.95 s of flight, cut by ViRKnockdown).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 8, OffsetAngle = 180, PositionVar = "Up" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Up", Speed = 5.1, Gravity = 7, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION,
      IdealDistance = 8 } },
}

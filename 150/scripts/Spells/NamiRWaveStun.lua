-- NOT RETAIL: written for Amberline (150/scripts/README.md). Tidal Wave's hop: about 80 to a random side with gravity 60, at a speed that
-- makes it last 0.5 s (Riot: 154 to 166).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 80, InnerRadius = 78, ResultVar = "HopPos" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "HopPos", Speed = 160, Gravity = 60, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
      IdealDistance = 80 } },
}

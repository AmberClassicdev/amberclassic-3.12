-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Moonfall's pull: the unit is drawn toward Diana, then DianaArcSlow takes over when the stun ends.
-- Riot's own 1.0.0.150 server (NA spectator replay 97b41d48, 29/10/2012, 9 Moonfalls, 25 pulled units): each unit was drawn in a straight
-- line toward Diana's centre until 100 from it (end 96-101 from the centre fitted on the pull lines, pulls of 35 to 312 units, no cap),
-- by a WaypointGroupWithSpeed at 400 units/s (395-405) with gravity 11, starting with the stun. The stun (0.5 s) left at the first buff
-- update after the pull ended, or after the cast for a unit already within 100 (0.13-0.16 s on), and DianaArcSlow came with its end.
-- 3.12: patch notes V1.0.0.153, 'Maximum pull distance reduced'. Replay of 3.11 (9574a95f, 28 pulled units, Diana's centre fitted on the pull
-- lines): a unit is drawn to 125 from her, by 150 units at most and 10 at least (gravity 30 instead of 50), always in 0.33 s.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "SlowDuration", RequiredVarTable = "InstanceVars" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "LandPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Release", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = false } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = false } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { DestVar = "Distance", ObjectVar = "Owner", PointVar = "LandPos" } },
  { Function = BBMath, Params = { Src1Var = "Distance", Src1Value = 0, Src2Value = 125, DestVar = "Pull", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Pull", Src1Value = 0, Src2Value = 150, DestVar = "Pull", MathOp = MO_MIN } },
  { Function = BBSetVarInTable, Params = { DestVar = "PullGravity", SrcValue = 50 } },
  { Function = BBIf, Params = { Src1Var = "Pull", Value2 = 10, CompareOp = CO_LESS_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Pull", SrcValue = 10 } },
    { Function = BBSetVarInTable, Params = { DestVar = "PullGravity", SrcValue = 30 } },
  } },
  { Function = BBMath, Params = { Src1Var = "Distance", Src2Var = "Pull", Src1Value = 0, Src2Value = 0, DestVar = "KeepBack", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Pull", Src1Value = 0, Src2Value = 0.33, DestVar = "PullSpeed", MathOp = MO_DIVIDE } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "LandPos", Speed = 0, SpeedVar = "PullSpeed", Gravity = 0, GravityVar = "PullGravity", IdealDistance = 0,
      MoveBackBy = 0, MoveBackByVar = "KeepBack", MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Release", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "Release", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { Status = SetCanMove, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetStatus, Params = { Status = SetCanAttack, TargetVar = "Owner", SrcValue = true } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "NextBuffVars", DestVar = "MoveSpeedMod", SrcVar = "MoveSpeedMod", SrcVarTable = "InstanceVars" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "DianaArcSlow", BuffAddType = BUFF_STACKS_AND_OVERLAPS, BuffType = BUFF_Slow, Duration = 0, DurationVar = "SlowDuration", DurationVarTable = "InstanceVars", MaxStack = 100, NumberOfStacks = 1, StacksExclusive = true, CanMitigateDuration = false, BuffVarsTable = "NextBuffVars", TickRate = 0 } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Release", DestVarTable = "InstanceVars", SrcVar = "Now" } },
}

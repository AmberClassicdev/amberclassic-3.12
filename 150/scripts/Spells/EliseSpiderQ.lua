-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Venomous Bite's lunge (see EliseSpiderQCast and CharScriptElise's CharOnSpellCast); the target is the buff's caster. The bite is the cast's.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "TargetPos", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "InstanceVars", DestVar = "Started", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  -- The dash goes out on the first update, so the cast's answer reaches the client before it. Reconstruction: the 4.14 traffic the RiotZed
  -- kit records starts the leap with the cast; the order of the two within one frame is not known.
  { Function = BBIf, Params = { Src1Var = "Started", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVarTable = "InstanceVars", DestVar = "Started", SrcValue = 1 } },
    -- 3.11 and 3.12 replays (10 games, 213 leaps): she stops 75 short of contact, 188 from the centre of a champion and 159 from a lane
    -- minion's (65 before), and leaps on the spot when she is closer. Her spiderlings leap 0.26 to 0.29 s after the cast there, to near 200
    -- from the target, at speeds whose rule is not known: theirs is left as it was.
    { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Attacker", DestVar = "Gap" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "LeapFrom" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "PreyPos" } },
    { Function = BBDistanceBetweenPoints, Params = { Point1Var = "LeapFrom", Point2Var = "PreyPos", DestVar = "LeapBack" } },
    { Function = BBMath, Params = { Src1Var = "LeapBack", Src2Var = "Gap", Src1Value = 0, Src2Value = 0, DestVar = "LeapBack", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "LeapBack", Src1Value = 0, Src2Value = 75, DestVar = "LeapBack", MathOp = MO_ADD } },
    -- Elise keeps her facing: Riot's 1.0.0.150 servers send this leap (1200, gravity 10) with the keep-facing flag (34 of 34).
    { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "TargetPos", TargetVarTable = "InstanceVars", Speed = 1200, Gravity = 10, IdealDistance = 0, MoveBackBy = 0, MoveBackByVar = "LeapBack", MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 2500, Flags = "AffectFriends AffectMinions NotAffectSelf ", IteratorVar = "Pet" }, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Pet", BuffName = "EliseSpiderlingStats", AttackerVar = "Owner" }, SubBlocks = {
        { Function = BBMove, Params = { UnitVar = "Pet", TargetVar = "TargetPos", TargetVarTable = "InstanceVars", Speed = 1200, Gravity = 10, IdealDistance = 0, MoveBackBy = 65, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION } },
      } },
    } },
  } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}

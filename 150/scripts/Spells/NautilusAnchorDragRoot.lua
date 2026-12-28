-- Nautilus, Dredge Line: the enemy's pull to the meeting point (see NautilusAnchorDrag.lua). NOT RETAIL: written for Amberline.
OnBuffActivateBuildingBlocks = {
  -- 3.12 replays: sight of 200 on the unit hooked for 1.5 s, given to Nautilus's team (4 of 4).
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "SeerTeam" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "SeerTeam", Radius = 200, TargetVar = "Owner", Duration = 1.5, SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Destination", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Destination", SrcVar = "Destination", SrcVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
  { Function = BBRequireVar, Params = { RequiredVar = "VictimSpeed", RequiredVarTable = "InstanceVars" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Destination", Speed = 0, SpeedVar = "VictimSpeed", SpeedVarTable = "InstanceVars", Gravity = 0, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
      IdealDistance = 0 } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanCast } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}

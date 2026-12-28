-- NOT RETAIL: written for Amberline (150/scripts/README.md). A bloblet: out 650 at 710, then home at the speed that takes it 7.15 s (Riot:
-- 91 from 650, 44 from 312, 22 from 158). The other side sees it wherever it is (Riot: radius 1, 48 bloblets).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "TeamID", Value2 = TEAM_ORDER, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "FoeTeam", SrcValue = TEAM_CHAOS } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "FoeTeam", SrcValue = TEAM_ORDER } },
  } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "FoeTeam", Radius = 1, TargetVar = "Owner", Duration = 10,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Bulk", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Armor", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Resist", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Far", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Home", RequiredVarTable = "InstanceVars" } },
  { Function = BBGetStat, Params = { Stat = GetArmor, TargetVar = "Owner", DestVar = "Now" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Own", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Bulk", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Own", Src2Value = 0,
      DestVar = "More", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
  { Function = BBIncMaxHealth, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "More", DeltaVarTable = "InstanceVars",
      IncCurrentHealth = true } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Armor",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Resist",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.03, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Far", TargetVarTable = "InstanceVars", Speed = 710, Gravity = 10,
          MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
          MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0 } },
    } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "Phase", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.95, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Phase", DestVarTable = "InstanceVars", SrcValue = 2 } },
      { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "Home", PointVarTable = "InstanceVars",
          DestVar = "Way" } },
      { Function = BBMath, Params = { Src1Var = "Way", Src1Value = 0, Src2Value = 7.15, DestVar = "Speed", MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Speed", Src1Value = 0, Src2Value = 5, DestVar = "Speed", MathOp = MO_MAX } },
      { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Home", TargetVarTable = "InstanceVars", Speed = 0,
          SpeedVar = "Speed", Gravity = 0, MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
          MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0 } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Sight", BubbleIDVarTable = "InstanceVars" } },
}
BuffOnDeathBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "ZacKiller", DestVarTable = "CharVars", SrcVar = "Attacker" } },
  { Function = BBMath, Params = { Src1Var = "ZacBlobs", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "ZacBlobs",
      DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vault as Valor: 100 short of the unit, and no leap back, no mark. QuinnE's
-- buff does the rest.
TargetExecuteBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", DestVarTable = "NextBuffVars", SrcVar = "Target" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Valor", DestVarTable = "NextBuffVars", SrcValue = 1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnGhost", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnE",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell3", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = false } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "FromHere", DestVar = "Gap" } },
  { Function = BBMath, Params = { Src1Var = "Gap", Src1Value = 0, Src2Value = 50, DestVar = "Gap", MathOp = MO_MAX } },
  { Function = BBMath, Params = { Src1Value = 89000, Src2Var = "Gap", Src2Value = 0, DestVar = "Speed", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Speed", Src1Value = 0, Src2Value = 1700, DestVar = "Speed", MathOp = MO_ADD } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBMoveToUnit, Params = { UnitVar = "Owner", TargetVar = "Target", Speed = 0, SpeedVar = "Speed", Gravity = 0,
      MoveBackBy = 100, MaxTrackDistance = 1200, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER } },
}

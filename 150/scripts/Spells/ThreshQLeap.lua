-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Leap: Thresh flies to the unit he holds at 1400, 75 past its centre, as
-- long as it is within 2000 (Riot, 21 leaps; this server ends a dash at the unit's centre at the farthest). The stun goes on to its end
-- (Riot: the wiki says it is removed, the replays keep ThreshQ to 1.57 s).
SelfExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "ThreshQPrey", SrcVarTable = "CharVars" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQHeld", ResetDuration = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Go", SrcVar = "ThreshQRefused", SrcVarTable = "CharVars" } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Prey", AttackerVar = "Owner", BuffName = "ThreshQ" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Go", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Go", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQLeap",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = false } },
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_DASH", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
        Lock = false } },
    { Function = BBMoveToUnit, Params = { UnitVar = "Owner", TargetVar = "Prey", Speed = 1400, Gravity = 0, MoveBackBy = -75,
        MaxTrackDistance = 2000, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
}

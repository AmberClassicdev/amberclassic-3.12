-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zac falls apart (Riot: 0.56 to 0.68 s until the bloblets).
OnBuffActivateBuildingBlocks = {
  { Function = BBStopMove, Params = { TargetVar = "Owner" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
  { Function = BBShowHealthBar, Params = { UnitVar = "Owner", Show = false } },
  { Function = BBPlayAnimation, Params = { AnimationName = "death_passive", ScaleTime = 0, TargetVar = "Owner", Loop = false,
      Blend = false, Lock = true } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Slow } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Damage } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_CombatDehancer } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Stun } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Snare } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Silence } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Taunt } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Fear } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Knockup } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthActive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 8.02, BuffVarsTable = "NextBuffVars", TickRate = 0.1, CanMitigateDuration = false, IsHiddenOnClient = false } },
}

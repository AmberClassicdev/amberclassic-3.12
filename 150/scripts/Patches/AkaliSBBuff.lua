-- NOT RETAIL. While she is in the shroud (this buff), an attack or a cast shows her and holds the stealth back for 1 second (AkaliHoldStealth); see AkaliSmokeBomb.
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", New = true, Value = { { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliHoldStealth", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } }, { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliSBStealth", ResetDuration = 0 } } } },
  { Global = "BuffOnSpellCastBuildingBlocks", New = true, Value = {
    { Function = BBIf, Params = { Src1Var = "CastingBreaksStealth", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliHoldStealth", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliSBStealth", ResetDuration = 0 } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "CastingBreaksStealth", Src1VarTable = "SpellVars", Value2 = false, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "DoesntTriggerSpellCasts", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliHoldStealth", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliSBStealth", ResetDuration = 0 } },
    } },
    } },
  } },
}

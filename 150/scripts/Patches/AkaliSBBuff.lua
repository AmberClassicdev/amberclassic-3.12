-- NOT RETAIL. While she is in the shroud (this buff), an attack or a cast shows her and holds the stealth back for 1 second (AkaliHoldStealth); see AkaliSmokeBomb.
-- 3.12 replays: Mark of the Assassin and Crescent Slash cast from the stealth play Spell1 and Spell2 over 0.35 s (15 of 15 and 5 of 5); cast in the open,
-- they send no clip (429 casts, 3.11 and 3.12).
Patches = {
  { Global = "BuffOnPreAttackBuildingBlocks", New = true, Value = { { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliHoldStealth", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } }, { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliSBStealth", ResetDuration = 0 } } } },
  { Global = "BuffOnSpellCastBuildingBlocks", New = true, Value = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AkaliSBStealth" }, SubBlocks = {
      { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
      { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "AkaliMota", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0.35, TargetVar = "Owner", Loop = false, Blend = true, Lock = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "AkaliShadowSwipe", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBPlayAnimation, Params = { AnimationName = "Spell2", ScaleTime = 0.35, TargetVar = "Owner", Loop = false, Blend = true, Lock = false } },
      } },
    } },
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

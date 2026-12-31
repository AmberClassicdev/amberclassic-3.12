-- NOT RETAIL: written for Amberline (150/scripts/README.md). Cell Division: the damage that would kill him, once per 300 s, is stopped and
-- he falls apart (ZacRebirthStart, then ZacRebirthActive).
PersistsThroughDeath = true
OnPreDamagePriority = 4
BuffOnPreDamageBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthStart" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthActive" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "ZacRebirthEnd" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
    } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthReady" }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Src2Var = "Health", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 1, DestVar = "DamageAmount", MathOp = MO_SUBTRACT } },
      { Function = BBSetVarInTable, Params = { DestVar = "ZacSplit", DestVarTable = "CharVars", SrcValue = 1 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacE", ResetDuration = 0 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacEMove", ResetDuration = 0 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacR", ResetDuration = 0 } },
      { Function = BBSetVarInTable, Params = { DestVar = "ZacSplit", DestVarTable = "CharVars", SrcValue = 0 } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthStart",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
          Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthCooldown",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
          Duration = 300, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      -- The passive icon's timer, set by Riot's 3.12 server with ZacRebirthCooldown (12 of 12 in 2 games); ZacRebirthCooldown clears it.
      { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 300 } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthReady",
          ResetDuration = 0 } },
    } },
  } },
}

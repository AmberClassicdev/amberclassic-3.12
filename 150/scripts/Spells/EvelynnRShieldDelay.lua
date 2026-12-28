-- NOT RETAIL. Agony's Embrace (1.0.0.150): the wait before the shield. EvelynnR.lua adds it on Evelynn with InstanceVars.Shield; when it
-- ends, she gains EvelynnRShield for 6 s. Riot's 1.0.0.150/151 traffic: evelynn_r_shield.troy 0.26 to
-- 0.49 s after evelynn_r_cas.troy in 35 of 36 casts, mean 0.40. Internal: Riot never sends such a buff.
OnBuffActivateBuildingBlocks = {
  {Function = BBRequireVar, Params = {RequiredVar = "Shield", RequiredVarTable = "InstanceVars"}},
}
-- 3.11: the shield comes 0.46 to 0.49 s after the hit (32 of 32), to the step: this timer ends the wait, not the pass on which a buff runs out.
BuffOnUpdateActionsBuildingBlocks = {
  {Function = BBExecutePeriodically, Params = {TimeBetweenExecutions = 0.47, TrackTimeVar = "Wait312", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false}, SubBlocks = {
    {Function = BBSpellBuffRemoveCurrent, Params = {TargetVar = "Owner"}},
  }},
}
OnBuffDeactivateBuildingBlocks = {
  {Function = BBIf, Params = {Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD}, SubBlocks = {
    {Function = BBSetVarInTable, Params = {DestVar = "Shield", DestVarTable = "NextBuffVars", SrcVar = "Shield", SrcVarTable = "InstanceVars"}},
    {Function = BBSpellBuffAdd, Params = {TargetVar = "Owner", AttackerVar = "Owner", BuffName = "EvelynnRShield", BuffAddType = BUFF_REPLACE_EXISTING,
      StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 6, BuffVarsTable = "NextBuffVars",
      TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false}},
  }},
}

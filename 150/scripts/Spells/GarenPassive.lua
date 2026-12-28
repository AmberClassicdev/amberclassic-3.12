-- NOT RETAIL: written for Amberline (150/scripts/README.md). Perseverance: after 9 s without a hit from a champion, a turret or a monster
-- Garen regenerates 0.4 percent of his maximum health per second (3.03 notes, 3.12 text). The 3.12 passive description says 10 s; Riot's
-- tooltip value is 9 and the regeneration comes back 9 to 10 s after the last hit, a 9 s timer looked at once a second. An enemy champion's
-- ability that touches him without damage counts too (3.12 text). Tooltip: @f1@ per 5 s, whole number, and @f2@ the delay (Riot: 14 and 9).
BuffOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Owner", CompareOp = CO_EQUAL }, SubBlocks = {
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "AttackerTeam" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Counts", SrcValue = 0 } },
      { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Counts", SrcValue = 1 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Counts", SrcValue = 1 } },
      } },
      { Function = BBIf, Params = { Src1Var = "AttackerTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Counts", SrcValue = 1 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Counts", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenPassiveCooldown",
            BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 9, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
BuffOnBeingSpellHitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenPassiveCooldown",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 9,
          BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastCheck", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "GarenPassiveCooldown" }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "GarenPassiveHeal" }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenPassiveHeal",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
              Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 10, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.02, DestVar = "PerFive", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "PerFive", Src1Value = 0, Src2Value = 0, DestVar = "PerFive", MathOp = MO_ROUND } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "PerFive" } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 9, Index = 2 } },
  } },
}

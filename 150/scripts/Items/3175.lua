-- NOT RETAIL. Head of Kha'Zix (3.12), what the Bonetooth Necklace becomes when Rengar wins the hunt. Client text of 3.12: +10 armor
-- penetration, +5 % cooldown reduction, +25 movement speed, +2 attack damage per level, and the bonuses of 9 and 14 trophies. It neither
-- gains nor loses trophies (wiki, October 2013). RengarTrophyStacks at 14 is what his other scripts read (see Items/3166.lua).
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "RengarTrophyCarry", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Effective", DestVarTable = "InstanceVars", SrcValue = 14 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastSync", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetBuffCountFromAll, Params = { TargetVar = "Owner", BuffName = "RengarTrophyStacks", DestVar = "Shown" } },
    { Function = BBIf, Params = { Src1Var = "Shown", Value2 = 14, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveStacks, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarTrophyStacks", NumStacks = 100 } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarTrophyStacks",
          BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 100, NumberOfStacks = 14,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 2, DestVar = "Damage", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", DeltaVar = "Damage", Delta = 0 } },
  { Function = BBIf, Params = { Src1Var = "Effective", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatArmorPenetrationMod, TargetVar = "Owner", Delta = 10 } },
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.05 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Effective", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 25 } },
  } },
}
OnDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemoveStacks, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarTrophyStacks", NumStacks = 100 } },
}

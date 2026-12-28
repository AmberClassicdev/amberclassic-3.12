-- NOT RETAIL. Mercury's Treads - Homeguard (3.12). "[client text]" Shared with every other tenacity item. Homeguard: at the shop, out of combat for 8 seconds,
-- health and mana are restored and movement speed rises by 200%, decaying over 8 seconds (wiki, 2013). Riot's 3.12 replays:
-- BootsHomeguardSpeed, 8 seconds, renewed about once a second while the hero stays there. Any damage dealt or taken counts as combat here
-- (Reconstruction: the sources do not say which damage).
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3111, 3265, 3266, 3267, 3268, 3269, 3170, 3172, 3207}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentHardnessMod, TargetVar = "Owner", Delta = 0.35 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTenacity",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Hardening",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 2,
        BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastShop", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBIsNearShop312, Params = { UnitVar = "Owner", DestVar = "AtShop" } },
      { Function = BBIf, Params = { Src1Var = "AtShop", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBGetTime, Params = { DestVar = "Now" } },
        { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "LastFight", Src2VarTable = "InstanceVars",
            Src2Value = 0, DestVar = "Quiet", MathOp = MO_SUBTRACT } },
        { Function = BBIf, Params = { Src1Var = "Quiet", Value2 = 8, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
          { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "MaxHealth" } },
          { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
          { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "MaxMana" } },
          { Function = BBGetTime, Params = { DestVar = "HomeguardStart", DestVarTable = "CharVars" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsHomeguardSpeed",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
              Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars", SrcValue = -8 } },
}
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars" } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsHomeguardSpeed",
        ResetDuration = 0 } },
  } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars" } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsHomeguardSpeed",
        ResetDuration = 0 } },
  } },
}

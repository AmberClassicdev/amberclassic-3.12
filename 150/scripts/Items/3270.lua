-- NOT RETAIL. Boots of Mobility - Homeguard (3.12). "[client text]" The record holds 105 (120 with Alacrity); BootsOfMobilityDebuff takes 60 off for 5 seconds, and Riot's 3.12 replays send those
-- 5 seconds as the slot's cooldown. Homeguard: at the shop, out of combat for 8 seconds, health and mana are restored and movement speed
-- rises by 200%, decaying over 8 seconds (wiki, 2013). Riot's 3.12 replays: BootsHomeguardSpeed, 8 seconds, renewed about once a second
-- while the hero stays there. Any damage dealt or taken counts as combat here (Reconstruction: the sources do not say which damage).
ItemOnPreDamageBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars" } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsHomeguardSpeed",
        ResetDuration = 0 } },
  } },
}
ItemOnPreDealDamageBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Damage, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Fear, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Net, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Polymorph, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Silence, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Sleep, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Snare, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Stun, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Slow, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Taunt, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Blind, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Suppression, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
      } },
    } },
  } },
}
OnDeactivateBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff" }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
        ResetDuration = 0 } },
  } },
}
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars", SrcValue = -8 } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars" } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsHomeguardSpeed",
        ResetDuration = 0 } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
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

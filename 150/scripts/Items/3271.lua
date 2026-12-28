-- NOT RETAIL. Boots of Mobility - Captain (3.12). "[client text]"
-- The record holds 105 (120 with Alacrity); BootsOfMobilityDebuff takes 60 off for 5 seconds, and Riot's 3.12 replays send those 5 seconds
-- as the slot's cooldown. Captain: allied champions who move towards the holder gain 8% movement speed and nearby allied minions 20% (wiki,
-- 2013). Its buff in no 3.12 replay: names from the 3.12 client; the radius, 1200, is the record's EffectRadius.
ItemOnPreDamageBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsOfMobilityDebuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 5 } },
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
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastCaptain",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1200,
          Flags = "AffectFriends AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Owner", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "BootsCaptainSpeed",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0.75, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}

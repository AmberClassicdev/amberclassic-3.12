-- NOT RETAIL. Boots of Mobility - Furor (3.12). "[client text]"
-- The record holds 105 (120 with Alacrity); BootsOfMobilityDebuff takes 60 off for 5 seconds, and Riot's 3.12 replays send those 5 seconds
-- as the slot's cooldown. Furor: damage dealt by an attack or a single-target spell gives 12% movement speed decaying over 2 seconds (wiki,
-- 2013; buff text of the 3.12 client). Riot's 3.12 replays: BootsDeathmarchSpeed, 2 seconds, on minions as on champions. Areas, damage over
-- time and pets do not count, nor do buildings.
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
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_ATTACK }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBGetTime, Params = { DestVar = "DeathmarchStart", DestVarTable = "CharVars" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsDeathmarchSpeed",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
              Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
    { Function = BBIf, Params = { CompareOp = CO_DAMAGE_SOURCETYPE_IS, Value1 = DAMAGESOURCE_SPELL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBGetTime, Params = { DestVar = "DeathmarchStart", DestVarTable = "CharVars" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BootsDeathmarchSpeed",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
              Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}

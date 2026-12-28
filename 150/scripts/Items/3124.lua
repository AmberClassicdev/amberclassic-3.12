-- NOT RETAIL. Guinsoo's Rageblade (3.12). Client text of 3.12: "[client text]", "[client text]" Riot's 3.12 replays: RagebladeEnrage, 8 seconds, renewed by
-- the fight; 30 seconds on the slot. Reconstruction: a fight is damage dealt or taken.
ItemOnSpellCastBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DoesntTriggerSpellCasts", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Rageblade",
        BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 8, NumberOfStacks = 1,
        Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Rageblade",
      BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 8, NumberOfStacks = 1,
      Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
ItemOnMissBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Rageblade",
      BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 8, NumberOfStacks = 1,
      Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
ItemOnBeingDodgedBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Rageblade",
      BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 8, NumberOfStacks = 1,
      Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "Now" } },
    { Function = BBSetVarInTable, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars", SrcVar = "Now" } },
  } },
}
ItemOnDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetTime, Params = { DestVar = "Now" } },
    { Function = BBSetVarInTable, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars", SrcVar = "Now" } },
  } },
}
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LastFight", DestVarTable = "InstanceVars", SrcValue = -1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Seen", DestVarTable = "InstanceVars", SrcValue = -1 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3124},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "RagebladeEnrage" }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "LastFight", Src1VarTable = "InstanceVars", Src2Var = "Seen",
            Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Seen", DestVarTable = "InstanceVars", SrcVar = "LastFight",
              SrcVarTable = "InstanceVars" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RagebladeEnrage",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
              Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "RagebladePassive" }, SubBlocks = {
          { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
          { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
          { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Part",
              MathOp = MO_DIVIDE } },
          { Function = BBIf, Params = { Src1Var = "Part", Value2 = 0.5, CompareOp = CO_LESS_THAN }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RagebladeEnrage",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RagebladePassive",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                Duration = 30, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 30 } },
          } },
        } },
      } },
    } },
  } },
}

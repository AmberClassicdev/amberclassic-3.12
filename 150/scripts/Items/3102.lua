-- NOT RETAIL. Banshee's Veil (3.12). Client text of 3.12: "[client text]", "[client text]" Riot's 3.12 replays: BansheesVeil of 25000
-- seconds, 25 seconds on the slot. The shield is the 1.0.0.132 script (Patches/BansheesVeil.lua). A clone wears the shield its master has.
-- The regeneration lasts until it has given back the damage taken, 10 seconds at most (replays: damage / 9).
ItemOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 9, DestVar = "Time", MathOp = MO_DIVIDE } },
        { Function = BBMath, Params = { Src1Var = "Time", Src1Value = 0, Src2Value = 10, DestVar = "Time", MathOp = MO_MIN } },
        { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Owner", BuffName = "ItemBansheesVeilRegen", DestVar = "Left" } },
        { Function = BBIf, Params = { Src1Var = "Time", Src2Var = "Left", CompareOp = CO_GREATER_THAN }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemBansheesVeilRegen",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
              IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "BansheesVeilTimer" }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BansheesVeilTimer",
              BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 25 } },
        } },
      } },
    } },
  } },
}
OnActivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
    { Function = BBGetPetOwner, Params = { PetVar = "Owner", DestVar = "Caster" } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Caster", AttackerVar = "Caster", BuffName = "BansheesVeil" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "WillRemove", DestVarTable = "NextBuffVars", SrcValue = false } },
      { Function = BBSetVarInTable, Params = { DestVar = "ItemSlot", DestVarTable = "NextBuffVars", SrcVar = "Slot" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BansheesVeil",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_SpellShield, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastVeil",
        TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "BansheesVeilTimer" }, SubBlocks = {
          { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "BansheesVeil" }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "WillRemove", DestVarTable = "NextBuffVars", SrcValue = false } },
            { Function = BBSetVarInTable, Params = { DestVar = "ItemSlot", DestVarTable = "NextBuffVars", SrcVar = "Slot" } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BansheesVeil",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_SpellShield, MaxStack = 1, NumberOfStacks = 1,
                Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}
OnDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "BansheesVeil", ResetDuration = 0 } },
}

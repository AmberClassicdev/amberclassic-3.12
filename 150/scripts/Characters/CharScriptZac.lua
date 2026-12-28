-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zac, the Secret Weapon, 3.12.0.258: the buffs he always carries.
CharOnResurrectBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRespawnAnimation",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
CharOnActivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Cycle = 2, CritCycle = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacPassiveChunkDrop",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirth",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZacRebirthReady",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GlobalRunCycleManager",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Charging", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ChargeOrdered", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZacBlobs", DestVarTable = "CharVars", SrcValue = 0 } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

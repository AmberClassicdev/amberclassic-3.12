-- NOT RETAIL: written for Amberline (150/scripts/README.md). Lissandra, the Ice Witch, 3.12.0.258: the buffs she always carries, and
-- Iceborn (passive) spent in the frame of a cast: 18 s without it from there, 1 s less for each unit slowed by Ice Shard's spear or rooted
-- by Ring of Frost (measured on more than 80 waits; Frozen Tomb does not count). Glacial Path's second cast does not spend it. Riot = the
-- two 3.11 replays with Lissandra; the 3.12 notes do not change her.
CharOnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LissandraIceAt", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LissandraPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.1, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LissandraPassiveReady",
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
}
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBSetVarInTable, Params = { DestVar = "Spends", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LissandraQ", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Spends", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LissandraW", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Spends", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LissandraE", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Spends", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LissandraR", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Spends", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "LissandraE", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LissandraE" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Spends", SrcValue = 0 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Spends", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LissandraPassiveReady" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LissandraPassiveReady",
          ResetDuration = 0 } },
      { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 18, DestVar = "LissandraIceAt",
          DestVarTable = "CharVars", MathOp = MO_ADD } },
    } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

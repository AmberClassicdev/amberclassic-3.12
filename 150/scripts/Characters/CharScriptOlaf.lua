-- NOT RETAIL: written for Amberline (150/scripts/README.md). Olaf, the Berserker, 3.12.0.258, with his 3.12 abilities. Riot = the 3.12
-- replay with Olaf (one game). He always carries OlafBerzerkerRage (Berserker Rage) and OlafRagnarokPassiveBuff once Ragnarok is learned.
-- Each basic attack that lands takes 1 s off Reckless Swing's cooldown while it has any (tooltip; Riot sends what was left less 1).
-- Undertow's tooltip has no number of the script's; Reckless Swing's @f1@ is its cost, Effect2 percent of Effect1 + Coefficient x total
-- attack damage (Riot: 39.5 at the first rank).
CharOnActivateBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "OlafBerzerkerRage",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
CharOnLevelUpSpellBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Slot", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "OlafRagnarokPassiveBuff" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "OlafRagnarokPassiveBuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
          Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
    } },
  } },
}
CharOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Left", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBIf, Params = { Src1Var = "Left", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 1, DestVar = "Left", MathOp = MO_SUBTRACT } },
      { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, SlotNumber = 2, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
    } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "ELevel", SrcValue = 1 } },
    } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Cost", Effect = 1, SpellName = "OlafRecklessStrike", LevelVar = "ELevel" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "OlafRecklessStrike" } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Cost",
        MathOp = MO_ADD } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "OlafRecklessStrike", LevelVar = "ELevel" } },
    { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Cost",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Cost", Src1Value = 0, Src2Value = 0.01, DestVar = "Cost", MathOp = MO_MULTIPLY } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Cost", Index = 1, SlotNumber = 2, SlotType = SpellSlots,
        SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

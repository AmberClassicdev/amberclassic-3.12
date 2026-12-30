-- NOT RETAIL: written for Amberline (150/scripts/README.md). Aatrox, the Darkin Blade, 3.12.0.258: the buffs he always carries, Blood
-- Thirst from the first rank of W on (Riot), and the start of Dark Flight, which Riot plays in the frame of the cast. Riot = the six 3.11
-- replays with Aatrox; no 3.12 replay has him and the 3.12 notes do not change him.
CharOnActivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Cycle = 2, CritCycle = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "AatroxBorn", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "AatroxHits", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "AatroxFight", DestVarTable = "CharVars", SrcValue = -100 } },
  { Function = BBSetVarInTable, Params = { DestVar = "AatroxDrain", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassive",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.1, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxPassiveReady",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxRunCycleManager",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0.25, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "APBonusDamageToTowers",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ChampionChampionDelta",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
-- The well is empty after a real death: not proven.
CharOnResurrectBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Blood", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_OTHER } },
  { Function = BBMath, Params = { Src1Var = "Blood", Src1Value = 0, Src2Value = -1, DestVar = "Blood", MathOp = MO_MULTIPLY } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_OTHER, DeltaVar = "Blood" } },
}
CharOnLevelUpSpellBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Slot", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "AatroxWPower" }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "AatroxWLife" }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWLife",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}
CharOnSpellCastBuildingBlocks = {
  { Function = BBGetCastInfo, Params = { DestVar = "SpellName", Info = GetSpellName } },
  { Function = BBIf, Params = { Src1Var = "SpellName", Value2 = "AatroxQ", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
    { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Gap" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Clip", SrcValue = "Spell1" } },
    { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 350, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_Close", ScaleTime = 0, TargetVar = "Owner", Loop = false,
          Blend = true, Lock = true } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
          Lock = true } },
    } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Distance" } },
    { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 650, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 650, OffsetAngle = 0, PositionVar = "TargetPos" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcValue = 650 } },
    } },
    { Function = BBGetNearestPassablePosition, Params = { Owner = "Owner", PositionVar = "TargetPos", NewPositionVar = "TargetPos",
        Riot312Leap = true } },
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Price", Effect = 3, SpellName = "AatroxQ", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Var = "Health", Src2Value = 0, DestVar = "Price",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Value = 0.01, DestVar = "Price", MathOp = MO_MULTIPLY } },
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 1, DestVar = "Left", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "Paid", MathOp = MO_MIN } },
    { Function = BBMath, Params = { Src1Var = "Paid", Src1Value = 0, Src2Value = 0, DestVar = "Paid", MathOp = MO_MAX } },
    { Function = BBMath, Params = { Src1Var = "Paid", Src1Value = 0, Src2Value = -1, DestVar = "Loss", MathOp = MO_MULTIPLY } },
    { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Loss" } },
    { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_OTHER, DeltaVar = "Paid" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Aim", DestVarTable = "NextBuffVars", SrcVar = "TargetPos" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxQ",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
}
CharOnDisconnectBuildingBlocks = {
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = InventorySlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). Living Shadow's passive: Effect2 percent more bonus attack damage.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Gain", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "Level", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "ZedShadowDash", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
    { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "BonusAD" } },
    { Function = BBMath, Params = { Src1Var = "BonusAD", Src1Value = 0, Src2Var = "Gain", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "BonusAD", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "BonusAD", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Gain",
        MathOp = MO_MULTIPLY } },
    { Function = BBSetVarInTable, Params = { DestVar = "Gain", DestVarTable = "InstanceVars", SrcVar = "Gain" } },
    { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "Level", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "ZedShadowDash", LevelVar = "Level" } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Percent" } },
    { Function = BBIf, Params = { Src1Var = "Gain", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Gain", ValueVarTable = "InstanceVars", Index = 3,
          SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
}

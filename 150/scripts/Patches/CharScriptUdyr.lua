-- NOT RETAIL. Tiger Stance's tooltip values: 15% of his attack damage and the Tiger Strike's share by rank (3.12 replay: 8.417 and 67.332 at 56.11 attack damage).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTooltip", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TipDamage" } },
      { Function = BBMath, Params = { Src1Var = "TipDamage", Src1Value = 0, Src2Value = 0.15, DestVar = "TipBonus", MathOp = MO_MULTIPLY } },
      { Function = BBSetVarInTable, Params = { DestVar = "TipRatio", SrcValueByLevel = { 1.2, 1.3, 1.4, 1.5, 1.6 } } },
      { Function = BBMath, Params = { Src1Var = "TipDamage", Src1Value = 0, Src2Var = "TipRatio", Src2Value = 0, DestVar = "TipStrike", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TipBonus", Index = 1, SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "TipStrike", Index = 2, SlotNumber = 0, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
}

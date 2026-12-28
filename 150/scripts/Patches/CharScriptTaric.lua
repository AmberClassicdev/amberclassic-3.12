-- NOT RETAIL. CharScriptTaric (1.0.0.132 character script) with the tooltip values of Shatter in 3.12, which the 132 script does not write: 12% of his
-- armor (what the aura gives) and 20% of it (what the active adds). 3.12 replays: 4.483 and 7.472 at 37.36 armor, sent before the first rank too.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTooltipTime", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetArmor, TargetVar = "Owner", DestVar = "TotalArmor" } },
      { Function = BBMath, Params = { Src1Var = "TotalArmor", Src1Value = 0, Src2Value = 0.12, DestVar = "AuraArmor", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "AuraArmor", Index = 1, SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
      { Function = BBMath, Params = { Src1Var = "TotalArmor", Src1Value = 0, Src2Value = 0.2, DestVar = "ShatterArmor", MathOp = MO_MULTIPLY } },
      { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ShatterArmor", Index = 2, SlotNumber = 1, SlotType = SpellSlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Owner" } },
    } },
  } },
}

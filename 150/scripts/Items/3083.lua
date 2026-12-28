-- NOT RETAIL. Warmog's Armor (3.12). Client text of 3.12: "[client text]" It
-- is health regeneration (wiki, 2013).
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Regen", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.002, DestVar = "Regen",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.01, DestVar = "Shown", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Shown", Index = 2, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3083},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Regen",
        DeltaVarTable = "InstanceVars" } },
  } },
}

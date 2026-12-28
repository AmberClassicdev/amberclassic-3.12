-- NOT RETAIL. Atma's Impaler (3.12). Client text of 3.12: "[client text]"
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.015, DestVar = "Bonus",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 2, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3005},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
        DeltaVarTable = "InstanceVars" } },
  } },
}

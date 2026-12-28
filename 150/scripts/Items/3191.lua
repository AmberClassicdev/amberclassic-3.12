-- NOT RETAIL. Seeker's Armguard (3.12). Client text of 3.12: "[client text]" The tooltip shows both totals (@f1@, @f2@).
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 1, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 2, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
ItemOnKillBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3191},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Bonus", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.5, DestVar = "Bonus",
        DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Bonus", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 15, DestVar = "Bonus",
        DestVarTable = "InstanceVars", MathOp = MO_MIN } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 1, SlotNumber = 0,
        SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 2, SlotNumber = 0,
        SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3191},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
        DeltaVarTable = "InstanceVars" } },
    { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
        DeltaVarTable = "InstanceVars" } },
  } },
}

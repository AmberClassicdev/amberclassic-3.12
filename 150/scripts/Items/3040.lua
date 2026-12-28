-- NOT RETAIL. Seraph's Embrace (3.12). Client text of 3.12: "[client text]" The
-- active is Spells/ItemSeraphsEmbrace.lua.
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3003, 3007, 3040, 3048}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
        DeltaVarTable = "InstanceVars" } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIfPARTypeEquals, Params = { OwnerVar = "Owner", PARType = PAR_MANA }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.03, DestVar = "Bonus", DestVarTable = "InstanceVars",
        MathOp = MO_MULTIPLY } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 2, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}

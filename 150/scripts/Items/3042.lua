-- NOT RETAIL. Muramana (3.12). Client text of 3.12: "[client text]", "[client text]". The toggle is Spells/Muramana.lua. Riot's 3.12 replays:
-- @f1@ is 6% of the current mana.
OnActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3004, 3008, 3042, 3043}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
        DeltaVarTable = "InstanceVars" } },
  } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBIfPARTypeEquals, Params = { OwnerVar = "Owner", PARType = PAR_MANA }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.02, DestVar = "Bonus", DestVarTable = "InstanceVars",
        MathOp = MO_MULTIPLY } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Bonus", ValueVarTable = "InstanceVars", Index = 2, SlotNumber = 0,
      SlotNumberVar = "Slot", SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Mana", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Mana", Src1Value = 0, Src2Value = 0.06, DestVar = "Hit", MathOp = MO_MULTIPLY } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "Hit", Index = 1, SlotNumber = 0, SlotNumberVar = "Slot",
      SlotType = InventorySlots, SlotBook = SPELLBOOK_CHAMPION, TargetVar = "Attacker" } },
}
OnDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Muramana", ResetDuration = 0 } },
}

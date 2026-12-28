-- NOT RETAIL. Hextech Revolver (3.12). Client text of 3.12: "UNIQUE Passive: +12% Spell Vamp". The record holds no value for it. A unique
-- passive counts once however many copies are held.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3145},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentSpellVampMod, TargetVar = "Owner", Delta = 0.12 } },
  } },
}

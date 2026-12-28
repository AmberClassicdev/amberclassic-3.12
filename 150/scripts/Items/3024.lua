-- NOT RETAIL. Glacial Shroud (3.12). Client text of 3.12: "UNIQUE Passive: +10% Cooldown Reduction". The record holds no value for it. A
-- unique passive counts once however many copies are held.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3024},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
  } },
}

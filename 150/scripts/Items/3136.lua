-- NOT RETAIL. Haunting Guise (3.12). Client text of 3.12: "[client text]". Liandry's Torment (3151)
-- has the same named passive: one of them counts.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3151, 3136},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatMagicPenetrationMod, TargetVar = "Owner", Delta = 15 } },
  } },
}

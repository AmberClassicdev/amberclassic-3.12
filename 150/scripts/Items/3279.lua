-- NOT RETAIL. Ionian Boots of Lucidity - Alacrity (3.12). "UNIQUE Passive: +15% Cooldown Reduction". Alacrity: +15 movement speed, which
-- the record holds.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3158, 3275, 3276, 3277, 3278, 3279}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.15 } },
  } },
}

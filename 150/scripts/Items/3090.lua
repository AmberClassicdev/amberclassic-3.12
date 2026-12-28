-- NOT RETAIL. Wooglet's Witchcap (3.12). Client text of 3.12: "UNIQUE Passive: Increases Ability Power by 25%." The active is the one of
-- Zhonya's Hourglass.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3090},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentMagicDamageMod, TargetVar = "Owner", Delta = 0.25 } },
  } },
}

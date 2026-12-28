-- NOT RETAIL. Ionian Boots of Lucidity - Distortion (3.12). "UNIQUE Passive: +15% Cooldown Reduction". Distortion: Flash, Ghost and
-- Teleport cooldowns are reduced by 25%: ItemSummonerCooldown.cs.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
      ItemIDs = {3158, 3275, 3276, 3277, 3278, 3279}, DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.15 } },
  } },
}

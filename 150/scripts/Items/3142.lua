-- NOT RETAIL. Youmuu's Ghostblade (3.12). Client text of 3.12: "+10% Cooldown Reduction" (not unique), "UNIQUE Passive: +20 Armor
-- Penetration". The active is Spells/YoumusBlade.lua.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
  { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3142},
      DestVar = "Counted" } },
  { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIncStat, Params = { Stat = IncFlatArmorPenetrationMod, TargetVar = "Owner", Delta = 20 } },
  } },
}

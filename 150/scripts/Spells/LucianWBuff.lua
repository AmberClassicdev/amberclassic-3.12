-- NOT RETAIL: written for Amberline (150/scripts/README.md). Ardent Blaze's speed: Effect2 of LucianW for 2 s.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Speed", DestVarTable = "InstanceVars", Effect = 2, SpellName = "LucianW",
      LevelVar = "Level" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed",
      DeltaVarTable = "InstanceVars" } },
}

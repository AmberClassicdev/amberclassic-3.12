-- NOT RETAIL: written for Amberline (150/scripts/README.md). Heightened Senses' passive: Effect1 percent attack speed and Effect6 movement
-- speed for 3 s once she shoots a marked unit.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Haste", Effect = 1, SpellName = "QuinnW", LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Value = 0.01, DestVar = "Haste", MathOp = MO_MULTIPLY } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Speed", Effect = 6, SpellName = "QuinnW", LevelVar = "Level" } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste" } },
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed" } },
}

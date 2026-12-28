-- NOT RETAIL. VladimirTidesofBloodCost, Tides of Blood (E) (1.0.0.132 script) with the 3.12 value, read from the spell data.
-- Each stack gives Effect4 percent health regeneration, by rank; the 132 script writes 8% at every rank.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncPercentHPRegenMod" }, Count = 1,
    Before = {
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "TidesLevel312", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Percent312", Effect = 4, SpellName = "VladimirTidesofBlood", LevelVar = "TidesLevel312" } },
      { Function = BBMath, Params = { Src1Var = "Percent312", Src1Value = 0, Src2Value = 100, DestVar = "Regen312", MathOp = MO_DIVIDE } },
    },
    Set = { Delta = 0, DeltaVar = "Regen312" } },
}

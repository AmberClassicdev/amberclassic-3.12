-- NOT RETAIL: written for Amberline (150/scripts/README.md). Ragnarok's passive: Effect1 armor and magic resist, not while Ragnarok lasts.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "OlafRagnarok" }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBIf, Params = { Src1Var = "Level", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Gain", Effect = 1, SpellName = "OlafRagnarok", LevelVar = "Level" } },
      { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
      { Function = BBIncStat, Params = { Stat = IncFlatSpellBlockMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
    } },
  } },
}

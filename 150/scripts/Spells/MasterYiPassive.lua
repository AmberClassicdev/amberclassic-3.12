-- NOT RETAIL: written for Amberline (150/scripts/README.md). Double Strike's icon. It also holds the passive part of Wuju Style: Effect1
-- percent of his attack damage, while Wuju Style is ready or active. Riot = the 3.12 replays (two games with Master Yi). 8.264 more for
-- 82.64; it goes with the end of the active part and comes back when the ability is ready.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "WujuGain", DestVarTable = "CharVars", SrcValue = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "WujuGain", Src2VarTable = "CharVars", Src2Value = 0,
      DestVar = "Bare", MathOp = MO_SUBTRACT } },
  { Function = BBSetVarInTable, Params = { DestVar = "WujuGain", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "On", SrcValue = 0 } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "EWait", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
    { Function = BBIf, Params = { Src1Var = "EWait", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "On", SrcValue = 1 } },
    } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "WujuStyleSuperChargedVisual" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "On", SrcValue = 1 } },
  } },
  { Function = BBIf, Params = { Src1Var = "On", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 1, SpellName = "WujuStyle", LevelVar = "ELevel" } },
    { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Bare", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Gain",
        MathOp = MO_MULTIPLY } },
    { Function = BBSetVarInTable, Params = { DestVar = "WujuGain", DestVarTable = "CharVars", SrcVar = "Gain" } },
    { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
  } },
}

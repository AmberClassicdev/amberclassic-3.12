-- NOT RETAIL: written for Amberline (150/scripts/README.md). Frost Armor at work: armor and as many percent less of every slow. It lasts 2
-- s, 2 s more for each hit, 6 s at most (Riot: 2.00, 3.94, 5.81, 6.00; the wiki says 8).
PersistsThroughDeath = true
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "HeroLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Gain", SrcValue = 10 } },
  { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 6, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Gain", SrcValue = 15 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 11, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Gain", SrcValue = 20 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 16, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Gain", SrcValue = 25 } },
  } },
  { Function = BBIncStat, Params = { Stat = IncFlatArmorMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
  { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Value = 0.01, DestVar = "Resist", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentSlowResistMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Resist" } },
}

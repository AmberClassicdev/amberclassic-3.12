-- NOT RETAIL: written for Amberline (150/scripts/README.md). Frost Armor, the icon she always has. @f1@: 10, 15, 20 and 25 from levels 1,
-- 6, 11 and 16. Riot = one 3.12 replay and two 3.11 replays with Sejuani. 15 comes with level 6 and 20 with level 11 (the wiki of October
-- 2013 says 7 and 12); level 16 follows from the step and was not seen. Riot sends the value twice.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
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
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Gain" } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 2, ValueVar = "Gain" } },
  } },
}

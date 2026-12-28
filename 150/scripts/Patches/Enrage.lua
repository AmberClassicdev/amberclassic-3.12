-- NOT RETAIL. Enrage, Sion's E (1.0.0.132 script): maximum health for each kill. Patch notes V3.01 and the 3.12 tooltip: the gain is doubled against
-- champions, large minions and large monsters (list in BBIsLargeUnit). Target is the unit that died.
Patches = {
  { Global = "BuffOnKillBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "HPGain" }, Count = 1, Before = {
    { Function = BBIsLargeUnit, Params = { UnitVar = "Target", DestVar = "IsLarge" } },
    { Function = BBIf, Params = { Src1Var = "IsLarge", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "HPGain", Src1Value = 0, Src2Value = 2, DestVar = "HPGain", MathOp = MO_MULTIPLY } },
    } },
  } },
}

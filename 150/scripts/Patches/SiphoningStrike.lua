-- NOT RETAIL. SiphoningStrike (1.0.0.132 script): the mark Nasus's Q leaves on its target, +3 damage for each kill. Patch notes V3.01 and the 3.12
-- tooltip: the bonus is doubled (6) against champions, large minions and large monsters. 3.12 replays: the counter rises by 6 for these, 3 otherwise
-- (list in BBIsLargeUnit). Owner is the unit that died.
Patches = {
  { Global = "BuffOnDeathBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "DamageBonus" }, Count = 1, Blocks = {
    { Function = "Matched" },
    { Function = BBIsLargeUnit, Params = { UnitVar = "Owner", DestVar = "IsLarge" } },
    { Function = BBIf, Params = { Src1Var = "IsLarge", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "DamageBonus", DestVarTable = "NextBuffVars", SrcValue = 6 } },
    } },
  } },
}

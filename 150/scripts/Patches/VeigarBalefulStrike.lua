-- NOT RETAIL. VeigarBalefulStrike (1.0.0.132 script): +1 ability power for each kill of Veigar's Q. Patch notes V3.01 and the 3.12 tooltip: the bonus is
-- doubled (2) against champions, large minions and large monsters (list in BBIsLargeUnit). Target is the unit that died.
Patches = {
  { Global = "BuffOnKillBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusAdd" }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "KillAP", SrcValue = 1 } },
    { Function = BBIsLargeUnit, Params = { UnitVar = "Target", DestVar = "IsLarge" } },
    { Function = BBIf, Params = { Src1Var = "IsLarge", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "KillAP", SrcValue = 2 } },
    } },
    { Function = "Matched", Set = { Src1Var = "KillAP", Src1Value = 0 } },
  } },
  { Global = "BuffOnKillBuildingBlocks", Function = "BBIncPermanentStat", Count = 1, Set = { Delta = 0, DeltaVar = "KillAP" } },
}

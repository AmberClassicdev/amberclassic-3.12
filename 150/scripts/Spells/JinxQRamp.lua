-- NOT RETAIL: written for Amberline (150/scripts/README.md). The minigun's stacks, 2.5 s. When they run out they come back with one less
-- for another 2.5 s (Riot: the buff goes and is added again with 2, then 1; 700 times in six games of 3.12). The attack speed is given by
-- the weapon she holds (JinxQIcon, JinxQ).
-- The weapon puts the stacks back at its next step: this runs once for each stack.
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Expired", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "JinxDrop", DestVarTable = "CharVars", SrcValue = 1 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "JinxRamp", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
}

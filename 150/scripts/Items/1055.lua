-- NOT RETAIL. Doran's Blade (3.12). Client text of 3.12: "[client text]" Not unique: each copy heals.
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 5 } },
    } },
  } },
}

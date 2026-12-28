-- NOT RETAIL. YorickSpectral (1.0.0.132 script, Omen of War) with the V1.0.0.151 change "Now works properly with life steal". The 1.0.0.132 script takes the
-- attack's damage away and deals 1.2 x it + the bonus as one PROC hit, which steals no life. A 3.11 replay (48 of the 49 strikes that show a damage) has two hits:
-- the bonus with the 20 % (physical, no attack), then the attack itself. The total is the same.
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { Src2Var = "DamageAmount", Src1Value = 1.2 }, Count = 1,
    Set = { Src1Value = 0.2, DestVar = "AttackShare" } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { Src1Var = "DamageAmount", DestVar = "TotalDamage" }, Count = 1, Set = { Src1Var = "AttackShare" } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { Src1Var = "DamageAmount", Src2Var = "DamageAmount", MathOp = "MO_SUBTRACT" }, Count = 1, Blocks = {} },
}

-- NOT RETAIL. Mastery 634, Safeguard (3.12). The 3.12 release ships this script without code. Client text, point by point: "Reduces damage
--   taken from turrets by 5%".
-- Checked on 3.12 replays: x 0.95.
CharOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_MULTIPLY, Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0.95 } },
    } },
  } },
}

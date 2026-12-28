-- NOT RETAIL. Mastery 662, Honor Guard (3.12). The 3.12 release ships this script without code. Client text, point by point: "Reduces
--   damage taken by 3%".
-- Checked on 3.12 replays: x 0.97 after the flat reductions; true damage (Ignite) is left alone.
CharOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_MULTIPLY, Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0.97 } },
  } },
}

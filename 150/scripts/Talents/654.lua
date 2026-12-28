-- NOT RETAIL. Mastery 654, Reinforced Armor (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: critical strikes of monsters and minions x 0.9, before the flat reductions. Its order against mastery 641 is not
--   known (0.3 damage at most).
CharOnBeingHitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", CompareOp = CO_EQUAL, Value2 = HIT_Critical }, SubBlocks = {
      { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_MULTIPLY, Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 0.9 } },
    } },
  } },
}

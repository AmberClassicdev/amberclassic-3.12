-- NOT RETAIL. Mastery 524, Destruction (3.12). The 3.12 release ships this script without code. Client text, point by point: "Increases
--   damage to turrets by 5%".
-- Checked on 3.12 replays: damage to turrets x 1.05. True damage is left alone, as the other damage masteries do (not seen on a turret).
CharOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
      { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_MULTIPLY, Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.05 } },
    } },
  } },
}

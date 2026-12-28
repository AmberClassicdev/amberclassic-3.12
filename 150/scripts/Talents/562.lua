-- NOT RETAIL. Mastery 562, Executioner (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: x 1.05 on targets below half of their health, never on a turret. The hook has the shape of mastery 262 of
--   1.0.0.132.
CharOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBGetPAROrHealth, Params = { Function = GetHealthPercent, OwnerVar = "Target", DestVar = "HealthPerc", PARType = PAR_MANA } },
        { Function = BBIf, Params = { Src1Var = "HealthPerc", CompareOp = CO_LESS_THAN, Value2 = 0.5 }, SubBlocks = {
          { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_MULTIPLY, Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.05 } },
        } },
      } },
    } },
  } },
}

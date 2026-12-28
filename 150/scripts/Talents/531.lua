-- NOT RETAIL. Mastery 531, Havoc (3.12). The 3.12 release ships this script without code. Client text, point by point: "Increases damage by
--   0.67% | Increases damage by 1.33% | Increases damage by 2.00%".
-- Checked on 3.12 replays: damage x 1.0067, x 1.0133 and x 1.02. The hook has the shape of mastery 234 of 1.0.0.132 (true damage is left
--   alone).
CharOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
    { Function = BBSetVarInTable, Params = { DestVar = "DamageMultiplier", SrcValueByLevel = { 1.0067, 1.0133, 1.02 } } },
    { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_MULTIPLY, Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "DamageMultiplier", Src2Value = 0 } },
  } },
}

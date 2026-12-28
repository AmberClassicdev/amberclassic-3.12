-- NOT RETAIL. Mastery 631, Unyielding (3.12). The 3.12 release ships this script without code. Client text, point by point: "Reduces damage
--   taken from champions by 1 | Reduces damage taken from champions by 2".
-- Checked on 3.12 replays: 1 and 2 taken off after armor or magic resist, on the damage of champions; true damage (Ignite) is left alone.
CharOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Block", SrcValueByLevel = { 1, 2 } } },
      { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_SUBTRACT, Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Block", Src2Value = 0 } },
      { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
      } },
    } },
  } },
}

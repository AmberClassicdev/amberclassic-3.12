-- NOT RETAIL. Mastery 641, Block (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: 3 taken off before armor, on the basic attacks of champions.
CharOnBeingHitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = TRUE_DAMAGE, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Block", SrcValue = 3 } },
      { Function = BBMath, Params = { DestVar = "DamageAmount", MathOp = MO_SUBTRACT, Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Block", Src2Value = 0 } },
      { Function = BBIf, Params = { Src1Var = "DamageAmount", Value2 = 0, CompareOp = CO_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
      } },
    } },
  } },
}

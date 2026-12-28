-- NOT RETAIL. Bloodlust (Q) (1.0.0.132 script) with the V3.03 change: "Ability power ratio adjusted to 0.3 + 0.012 per Fury consumed (total 1.5 at maximum
-- Fury) from 1.5". Both ratios are read from the spell data (Coefficient, Coefficient2).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "AbilityPowerMod" }, Count = 1,
    Blocks = {
      { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio312", Coefficient = 1, SpellName = "Bloodlust" } },
      { Function = BBGetSpellCoefficient, Params = { DestVar = "FuryRatio312", Coefficient = 2, SpellName = "Bloodlust" } },
      { Function = BBMath, Params = { Src1Var = "FuryRatio312", Src2Var = "currentFury", Src1Value = 0, Src2Value = 0, DestVar = "FuryRatio312", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Ratio312", Src2Var = "FuryRatio312", Src1Value = 0, Src2Value = 0, DestVar = "Ratio312", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Ratio312", Src2Var = "SpellPower", Src1Value = 0, Src2Value = 0, DestVar = "AbilityPowerMod", MathOp = MO_MULTIPLY } },
    } },
}

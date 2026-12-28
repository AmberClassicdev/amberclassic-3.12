-- NOT RETAIL. RivenPassive, Runic Blade (1.0.0.132 script: 5 to 15 plus 50% of the bonus attack damage). Patch notes V3.02: a charge adds 20 to 50% of
-- Riven's total attack damage by level. The steps are from 3.12 replays (first value of the buff's tooltip): 20/25/30/35/40/45/50% at levels
-- 1, 3, 6, 9, 12, 15 and 18; the second value is the bonus itself, the third is 3 (charges). Blade of the Exile adds 20% of the total attack
-- damage after this cast, so the tooltip counts it as the 1.0.0.132 script did.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetBuffToolTipVar", Where = { Index = 1 }, Count = 1, Blocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "PassivePercent", SrcValueByLevel = { 0.2, 0.2, 0.25, 0.25, 0.25, 0.3, 0.3, 0.3, 0.35, 0.35, 0.35, 0.4, 0.4, 0.4, 0.45, 0.45, 0.45, 0.5, 0.5 } } },
    { Function = BBMath, Params = { Src1Var = "PassivePercent", Src1Value = 0, Src2Value = 100, DestVar = "DamageAmp", MathOp = MO_MULTIPLY } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "DamageAmp", Index = 1 } },
  } },
  { Global = "BuffOnSpellCastBuildingBlocks", Function = "BBSetBuffToolTipVar", Where = { Index = 2 }, Count = 1, Blocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "PassivePercent", SrcValueByLevel = { 0.2, 0.2, 0.25, 0.25, 0.25, 0.3, 0.3, 0.3, 0.35, 0.35, 0.35, 0.4, 0.4, 0.4, 0.45, 0.45, 0.45, 0.5, 0.5 } } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "PassivePercent", Src2Value = 0, DestVar = "PassiveAD", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "PassiveAD", Src1Value = 0, Src2Value = 1.2, DestVar = "PassiveAD", MathOp = MO_MULTIPLY } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "PassiveAD", Index = 2 } },
  } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusDamage" }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "PassivePercent", SrcValueByLevel = { 0.2, 0.2, 0.25, 0.25, 0.25, 0.3, 0.3, 0.3, 0.35, 0.35, 0.35, 0.4, 0.4, 0.4, 0.45, 0.45, 0.45, 0.5, 0.5 } } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "PassivePercent", Src2Value = 0, DestVar = "BonusDamage", MathOp = MO_MULTIPLY } },
  } },
  { Global = "BuffOnLevelUpBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "DamageAmp" }, Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "PassivePercent", SrcValueByLevel = { 0.2, 0.2, 0.25, 0.25, 0.25, 0.3, 0.3, 0.3, 0.35, 0.35, 0.35, 0.4, 0.4, 0.4, 0.45, 0.45, 0.45, 0.5, 0.5 } } },
    { Function = BBMath, Params = { Src1Var = "PassivePercent", Src1Value = 0, Src2Value = 100, DestVar = "DamageAmp", MathOp = MO_MULTIPLY } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetBuffToolTipVar", Where = { Index = 2 }, Count = 1, Blocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "PassivePercent", SrcValueByLevel = { 0.2, 0.2, 0.25, 0.25, 0.25, 0.3, 0.3, 0.3, 0.35, 0.35, 0.35, 0.4, 0.4, 0.4, 0.45, 0.45, 0.45, 0.5, 0.5 } } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "PassivePercent", Src2Value = 0, DestVar = "PassiveAD", MathOp = MO_MULTIPLY } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "PassiveAD", Index = 2 } },
  } },
}

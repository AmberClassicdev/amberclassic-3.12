-- NOT RETAIL. BootsHomeguardSpeed, the speed of the Homeguard enchantment (3.12): 200%, decaying over 8 seconds from the last visit to the
-- shop (wiki, 2013).
CastingBreaksStealth = true
DoesntBreakShields = false
DoesntTriggerSpellCasts = false
IsDamagingSpell = true
NotSingleTargetSpell = true
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetTime, Params = { DestVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "HomeguardStart", Src2VarTable = "CharVars", Src2Value = 0,
      DestVar = "Gone", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Gone", Src1Value = 0, Src2Value = 8, DestVar = "Left", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Left", Src2Value = 0, DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 2, DestVar = "Bonus", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus" } },
}

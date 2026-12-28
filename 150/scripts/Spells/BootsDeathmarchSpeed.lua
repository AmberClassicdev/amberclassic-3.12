-- NOT RETAIL. BootsDeathmarchSpeed, the speed of the Furor enchantment (3.12): 12%, decaying over 2 seconds from the last hit (wiki, 2013).
PersistsThroughDeath = true
NonDispellable = true
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetTime, Params = { DestVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "DeathmarchStart", Src2VarTable = "CharVars", Src2Value = 0,
      DestVar = "Gone", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Gone", Src1Value = 0, Src2Value = 2, DestVar = "Left", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Left", Src2Value = 0, DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
  { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0.12, DestVar = "Bonus", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus" } },
}

-- NOT RETAIL. Summon Voidling's tooltip: @f1@ and @f2@ are the voidling's health (200 + 50 per level) and damage (20 + 5 per level; 3.12 replays: 250/25 to 1100/110).
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 50, DestVar = "VoidHP", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "VoidHP", Src1Value = 0, Src2Value = 200, DestVar = "VoidHP", MathOp = MO_ADD } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "VoidHP", Index = 1 } },
    { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 5, DestVar = "VoidAD", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "VoidAD", Src1Value = 0, Src2Value = 20, DestVar = "VoidAD", MathOp = MO_ADD } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "VoidAD", Index = 2 } },
  } },
}

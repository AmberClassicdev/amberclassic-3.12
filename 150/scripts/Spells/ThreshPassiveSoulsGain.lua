-- NOT RETAIL: written for Amberline (150/scripts/README.md). The souls' icon: their count, the bonus and the value of one (RiotZed, 4.17
-- replays).
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "ThreshSouls", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0.75, DestVar = "Gain",
      MathOp = MO_MULTIPLY } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "ThreshSouls", ValueVarTable = "CharVars" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 2, ValueVar = "Gain" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0.75, Index = 3 } },
}

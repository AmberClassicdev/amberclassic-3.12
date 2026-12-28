-- NOT RETAIL. Mastery 523, Blast (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: same rule as the client text.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 0.25, 0.5, 0.75, 1 } } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "OwnerLevel" } },
  { Function = BBMath, Params = { DestVar = "Amount", MathOp = MO_MULTIPLY, Src1Var = "Amount", Src1Value = 0, Src2Var = "OwnerLevel", Src2Value = 0 } },
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

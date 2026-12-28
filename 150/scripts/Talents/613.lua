-- NOT RETAIL. Mastery 613, Durability (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: base stats of 150 champions at level 1 and level-ups.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 1.5, 3, 4.5, 6 } } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "OwnerLevel" } },
  { Function = BBMath, Params = { DestVar = "Amount", MathOp = MO_MULTIPLY, Src1Var = "Amount", Src1Value = 0, Src2Var = "OwnerLevel", Src2Value = 0 } },
  { Function = BBIncMaxHealth, Params = { TargetVar = "Owner", DeltaVar = "Amount", Delta = 0, IncCurrentHealth = false } },
}

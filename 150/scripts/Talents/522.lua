-- NOT RETAIL. Mastery 522, Deadliness (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: 3, 6, 9 and 12 Attack Damage at level 18, one eighteenth of it per level.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 3, 6, 9, 12 } } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "OwnerLevel" } },
  { Function = BBMath, Params = { DestVar = "Amount", MathOp = MO_MULTIPLY, Src1Var = "Amount", Src1Value = 0, Src2Var = "OwnerLevel", Src2Value = 0 } },
  { Function = BBMath, Params = { DestVar = "Amount", MathOp = MO_DIVIDE, Src1Var = "Amount", Src1Value = 0, Src2Value = 18 } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

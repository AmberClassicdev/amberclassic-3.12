-- NOT RETAIL. Mastery 743, Strength of Spirit (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: Health Regeneration per second = maximum Mana x 0.0025, 0.005 or 0.0075 / 5. The blocks are those of mastery 452
--   of 1.0.0.132.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "RegenPercent", SrcValueByLevel = { 0.0025, 0.005, 0.0075 } } },
  { Function = BBGetPAROrHealth, Params = { Function = GetMaxPAR, OwnerVar = "Owner", DestVar = "MaxMana", PARType = PAR_MANA } },
  { Function = BBMath, Params = { DestVar = "Regen", MathOp = MO_MULTIPLY, Src1Var = "RegenPercent", Src1Value = 0, Src2Var = "MaxMana", Src2Value = 0 } },
  { Function = BBMath, Params = { DestVar = "Regen", MathOp = MO_DIVIDE, Src1Var = "Regen", Src1Value = 0, Src2Value = 5 } },
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", DeltaVar = "Regen", Delta = 0 } },
}

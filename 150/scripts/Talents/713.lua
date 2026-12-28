-- NOT RETAIL. Mastery 713, Meditation (3.12). The 3.12 release ships this script without code. Client text, point by point: "+1 Mana Regen
--   per 5 seconds | +2 Mana Regen per 5 seconds | +3 Mana Regen per 5 seconds".
-- Checked on 3.12 replays: +0.2, +0.4 and +0.6 Mana per second.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 1, 2, 3 } } },
  { Function = BBMath, Params = { DestVar = "Amount", MathOp = MO_DIVIDE, Src1Var = "Amount", Src1Value = 0, Src2Value = 5 } },
  { Function = BBIncFlatPARRegenMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

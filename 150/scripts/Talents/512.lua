-- NOT RETAIL. Mastery 512, Fury (3.12). The 3.12 release ships this script without code. Client text, point by point: "+1% Attack Speed |
--   +2% Attack Speed | +3% Attack Speed | +4% Attack Speed".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 0.01, 0.02, 0.03, 0.04 } } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

-- NOT RETAIL. Mastery 762, Nimble (3.12). The 3.12 release ships this script without code. Client text, point by point: "+3% increased
--   Movement Speed".
-- Checked on 3.12 replays: base stats of 150 champions at level 1.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValue = 0.03 } },
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

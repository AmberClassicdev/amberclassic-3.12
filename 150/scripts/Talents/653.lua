-- NOT RETAIL. Mastery 653, Good Hands (3.12). The 3.12 release ships this script without code. Client text, point by point: "Reduces time
--   spent dead by 10%".
-- Checked on 3.12 replays: death time x 0.9.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValue = 0.1 } },
  { Function = BBIncStat, Params = { Stat = IncPercentRespawnTimeMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

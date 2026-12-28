-- NOT RETAIL. Mastery 533, Arcane Knowledge (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: 0.92 of the magic resist is left, multiplied with the other percentages.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValue = 0.08 } },
  { Function = BBIncStat, Params = { Stat = IncPercentMagicPenetrationMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

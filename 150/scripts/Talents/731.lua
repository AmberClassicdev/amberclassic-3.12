-- NOT RETAIL. Mastery 731, Greed (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: gold per 10 seconds.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 0.5, 1, 1.5, 2 } } },
  { Function = BBIncStat, Params = { Stat = IncFlatGoldPer10Mod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

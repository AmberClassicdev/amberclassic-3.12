-- NOT RETAIL. Mastery 742, Awareness (3.12). The 3.12 release ships this script without code. Client text, point by point: "Increases
--   Experience earned by 1.25% | Increases Experience earned by 2.5% | Increases Experience earned by 3.75% | Increases Experience earned
--   by 5%".
-- Checked on 3.12 replays: experience x 1.0125 to x 1.05.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 0.0125, 0.025, 0.0375, 0.05 } } },
  { Function = BBIncStat, Params = { Stat = IncPercentEXPBonus, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

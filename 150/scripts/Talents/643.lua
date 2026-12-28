-- NOT RETAIL. Mastery 643, Juggernaut (3.12). The 3.12 release ships this script without code. Client text, point by point: "Increases
--   maximum Health by 1.5% | Increases maximum Health by 2.75% | Increases maximum Health by 4%".
-- Checked on 3.12 replays: maximum Health x 1.015, x 1.0275 and x 1.04.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Amount", SrcValueByLevel = { 0.015, 0.0275, 0.04 } } },
  { Function = BBIncStat, Params = { Stat = IncPercentHPPoolMod, TargetVar = "Owner", DeltaVar = "Amount", Delta = 0 } },
}

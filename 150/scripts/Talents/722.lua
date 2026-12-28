-- NOT RETAIL. Mastery 722, Mastermind (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: every summoner spell x 0.96, x 0.93 and x 0.90. The spells read the share, as with mastery 463 in 1.0.0.132.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "SummonerCooldownBonus", SrcValueByLevel = { 0.04, 0.07, 0.1 }, DestVarTable = "AvatarVars" } },
}

-- NOT RETAIL. Mastery 744, Explorer (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: on Summoner's Rift the ward (item 2050) is in the inventory at the start. The 25 gold of the other maps come
--   from the text alone. The server hands both out.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryStartingWard", SrcValue = 2050 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryStartingWardGold", SrcValue = 25 } },
}

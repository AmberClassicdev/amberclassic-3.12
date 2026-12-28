-- NOT RETAIL. Mastery 642, Tenacious (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: durations of 2.5 seconds become 2.125 at three points, 1.381 with 35% Tenacity from an item. The server
--   multiplies the share with the other sources (HeroStats), and APBonusDamageToTowers shortens the effects of a champion that holds no
--   Tenacity item.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryTenaciousAmt", SrcValueByLevel = { 0.05, 0.1, 0.15 }, DestVarTable = "AvatarVars" } },
}

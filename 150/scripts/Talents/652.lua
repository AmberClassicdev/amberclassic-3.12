-- NOT RETAIL. Mastery 652, Legendary Armor (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the share also counts the armor of items, not only runes. The server applies it to the bonus part of the stat
--   (HeroStats).
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryLegendaryArmorAmt", SrcValueByLevel = { 0.02, 0.035, 0.05 }, DestVarTable = "AvatarVars" } },
}

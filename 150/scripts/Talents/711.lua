-- NOT RETAIL. Mastery 711, Summoner's Insight (3.12). The 3.12 release ships this script without code. Client text, point by point:
--   "[client text]".
-- Checked on 3.12 replays: Flash 285 seconds, Teleport 3.5 seconds, Clarity 50% of maximum Mana. Revive and Clairvoyance were not seen in a
--   replay. The spells read the flag, as with mastery 411 in 1.0.0.132.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "utilityMastery", SrcVar = "TalentLevel" } },
}

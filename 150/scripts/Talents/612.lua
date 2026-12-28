-- NOT RETAIL. Mastery 612, Perseverance (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: Health Regeneration per 5 seconds = 2, 4 or 6 x the missing share of Health, in a straight line. The live part
--   is in Patches/APBonusDamageToTowers.lua, the internal buff every champion carries, which already reads the 1.0.0.132 masteries the same
--   way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryPerseveranceAmt", SrcValueByLevel = { 2, 4, 6 }, DestVarTable = "AvatarVars" } },
}

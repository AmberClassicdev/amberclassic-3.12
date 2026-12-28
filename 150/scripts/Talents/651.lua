-- NOT RETAIL. Mastery 651, Defender (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: +1 Armor and +1 Magic Resist per enemy champion. The range (700) and the condition that the enemy is visible
--   come from the LoL wiki, page Defender. The live part is in Patches/APBonusDamageToTowers.lua, the internal buff every champion carries,
--   which already reads the 1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryDefenderAmt", SrcValue = 1 } },
}

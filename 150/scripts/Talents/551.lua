-- NOT RETAIL. Mastery 551, Frenzy (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the buff MasterAttackSpeedBuff (the name the release preloads), 2 seconds, renewed by a new critical strike on
--   any unit. The live part is in Patches/APBonusDamageToTowers.lua, the internal buff every champion carries, which already reads the
--   1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryFrenzy", SrcValue = true } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "masterattackspeedbuff" } },
}

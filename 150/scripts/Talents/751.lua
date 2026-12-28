-- NOT RETAIL. Mastery 751, Pickpocket (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: 5 gold for melee and 3 for ranged champions, buff MasteryPickpocketCD (the name the release preloads) for 5
--   seconds, its tooltip counting the gold. The live part is in Patches/APBonusDamageToTowers.lua, the internal buff every champion
--   carries, which already reads the 1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryPickpocket", SrcValue = true } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "masterypickpocketcd" } },
}

-- NOT RETAIL. Mastery 712, Wanderer (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: +0.67%, +1.33% and +2% while the internal buff MasteryInitiator (the name the release preloads) is absent;
--   dealing or taking damage gives it for 5 seconds. The live part is in Patches/APBonusDamageToTowers.lua, the internal buff every
--   champion carries, which already reads the 1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryWandererAmt", SrcValueByLevel = { 0.0067, 0.0133, 0.02 }, DestVarTable = "AvatarVars" } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadSpell, Params = { Name = "masteryinitiator" } },
}

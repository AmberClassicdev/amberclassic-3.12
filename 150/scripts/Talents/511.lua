-- NOT RETAIL. Mastery 511, Summoner's Wrath (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the four flags of the summoner spells are one AvatarVars flag, as in 1.0.0.132 (mastery 211); Ignite gives +5
--   Attack Damage and +5 Ability Power while it is on cooldown, Exhaust adds SummonerExhaustDebuff, Ghost lasts with 35. Garrison was not
--   seen in a replay. The live part is in Patches/APBonusDamageToTowers.lua, the internal buff every champion carries, which already reads
--   the 1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "offensiveMastery", SrcVar = "TalentLevel" } },
}

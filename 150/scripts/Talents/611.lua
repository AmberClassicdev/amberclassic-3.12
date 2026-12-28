-- NOT RETAIL. Mastery 611, Summoner's Resolve (3.12). The 3.12 release ships this script without code. Client text, point by point:
--   "[client text]".
-- Checked on 3.12 replays: Heal gives +5 Health per level while it is a chosen spell, Smite gives 10 gold, Barrier +20. The second added to
--   Cleanse was not seen in a replay. The live part is in Patches/APBonusDamageToTowers.lua, the internal buff every champion carries,
--   which already reads the 1.0.0.132 masteries the same way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "defensiveMastery", SrcVar = "TalentLevel" } },
}

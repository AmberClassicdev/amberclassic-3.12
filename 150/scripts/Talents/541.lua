-- NOT RETAIL. Mastery 541, Lethality (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the replicated critical damage rises by 0.025 per point on ranged champions, 0.05 on melee ones. The live part
--   is in Patches/APBonusDamageToTowers.lua, the internal buff every champion carries, which already reads the 1.0.0.132 masteries the same
--   way.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryLethalityAmt", SrcValueByLevel = { 0.025, 0.05 }, DestVarTable = "AvatarVars" } },
}

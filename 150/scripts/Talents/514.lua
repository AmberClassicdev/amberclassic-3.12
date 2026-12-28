-- NOT RETAIL. Mastery 514, Butcher (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: +2 and +4 before the damage multipliers, on minions and monsters. The amount is read by APBonusDamageToTowers,
--   as mastery 214 in 1.0.0.132.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryButcher", SrcValue = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryButcherAmt", SrcValueByLevel = { 2, 4 }, DestVarTable = "AvatarVars" } },
}

-- NOT RETAIL. Mastery 624, Bladed Armor (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: 6 true damage. APBonusDamageToTowers deals it, as mastery 334 in 1.0.0.132.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryBladedArmor", SrcValue = true } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryBladedArmorAmt", SrcValue = 6 } },
}

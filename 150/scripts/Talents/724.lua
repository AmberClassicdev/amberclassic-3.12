-- NOT RETAIL. Mastery 724, Artificer (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the cooldown the script of an activated item sets is x 0.925 or x 0.85; cooldown reduction is not in it, wards
--   and potions are not changed. The server applies it (MasteryItemCooldown).
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Level", SrcVar = "TalentLevel" } },
  { Function = BBSetVarInTable, Params = { DestVar = "MasteryArtificerAmt", SrcValueByLevel = { 0.075, 0.15 }, DestVarTable = "AvatarVars" } },
}

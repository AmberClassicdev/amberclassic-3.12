-- NOT RETAIL. Mastery 721, Scout (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the ward gets MasteryScoutBuff (Spells/MasteryScoutBuff.lua). The ward scripts read the flag, as with mastery
--   424 in 1.0.0.132.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "Scout", SrcValue = true } },
}

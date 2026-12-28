-- NOT RETAIL. Mastery 734, Biscuiteer (3.12). The 3.12 release ships this script without code. Client text, point by point: "[client text]".
-- Checked on 3.12 replays: the item is in the inventory at the start. The client text names it (Total Biscuit of Rejuvenation, item 2009).
--   On the Howling Abyss a Poro-Snax (item 2052) comes in addition: LoL wiki, pages Biscuiteer, Poro-Snax and Total Biscuit of Rejuvenation
--   as they stood in October 2013. The V3.6 notes announced it for sale at 35 gold; the 3.12 item is out of the shop and has no price. No
--   replay of that map: its place after the biscuit is a choice. The server hands both out.
SetVarsByLevelBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryStartingItem", SrcValue = 2009 } },
  { Function = BBSetVarInTable, Params = { DestVarTable = "AvatarVars", DestVar = "MasteryStartingSnack", SrcValue = 2052 } },
}

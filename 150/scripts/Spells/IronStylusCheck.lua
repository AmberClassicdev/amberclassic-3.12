-- NOT RETAIL. The mark that halves a second Locket shield (Spells/IronStylus.lua). Riot's 3.12 replays: type 3, 8 seconds.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}

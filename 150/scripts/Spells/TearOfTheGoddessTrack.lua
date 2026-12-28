-- NOT RETAIL. TearOfTheGoddessTrack (3.12): the mark that keeps the bonus mana of Tear of the Goddess while the item is swapped or
-- upgraded. The items hold the charges (Items/3070.lua and the others). Hidden: never in Riot's 3.12 replays.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}
PersistsThroughDeath = true

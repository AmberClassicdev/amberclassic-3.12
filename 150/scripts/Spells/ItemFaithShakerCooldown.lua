-- NOT RETAIL. The 7.5 seconds during which Ohmwrecker leaves a turret alone (Spells/ItemFaithShaker.lua).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}

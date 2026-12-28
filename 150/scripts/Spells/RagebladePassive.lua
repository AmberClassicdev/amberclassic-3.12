-- NOT RETAIL. RagebladePassive (3.12): the 30 seconds before Guinsoo's Rageblade can enrage again. Hidden; the slot shows the time.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}
PersistsThroughDeath = true

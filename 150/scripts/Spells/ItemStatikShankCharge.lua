-- NOT RETAIL. ItemStatikShankCharge, the Static Charges of Statikk Shiv (3.12), one stack each. The item holds the rest (Items/3087.lua).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}
PersistsThroughDeath = true

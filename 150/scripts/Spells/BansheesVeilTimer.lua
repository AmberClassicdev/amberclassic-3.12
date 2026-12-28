-- NOT RETAIL. BansheesVeilTimer (3.12): the 25 seconds without damage from a champion before the shield of Banshee's Veil comes back.
-- Hidden; the slot shows the time.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "On", DestVarTable = "InstanceVars", SrcValue = true } },
}
PersistsThroughDeath = true

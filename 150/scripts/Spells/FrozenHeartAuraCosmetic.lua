-- NOT RETAIL. FrozenHeartAuraCosmetic, the icon of Frozen Heart's aura on a champion (3.12). It does nothing by itself.
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = true } },
}

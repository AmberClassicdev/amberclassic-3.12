-- NOT RETAIL. CharScriptTrundle (1.0.0.132 script): Chomp's tooltip shows the 3.12 attack damage ratio (Effect3, patch notes V3.6).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "Scaling" }, Count = 1, Set = { SrcValueByLevel = { 1, 1.05, 1.1, 1.15, 1.2 } } },
}

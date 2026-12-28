-- NOT RETAIL: written for Amberline (150/scripts/README.md). Wuju Style is ready: his swords glow (the client's own effects) and he moves
-- with the clips of that state (Riot).
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE", OverrideAnim = "_WUJU", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE2", OverrideAnim = "_WUJU2", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASECRIT", OverrideAnim = "_WUJUCRIT", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASEPASSIVE", OverrideAnim = "_WUJUPASSIVE", OwnerVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASECRIT", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASEPASSIVE", OwnerVar = "Owner" } },
}

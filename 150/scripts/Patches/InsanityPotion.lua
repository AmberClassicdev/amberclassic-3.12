-- NOT RETAIL. InsanityPotion, Insanity Potion (R) (1.0.0.132 script) with the V3.04 change: "No longer reduces the duration of disables".
Patches = {
  { Global = "BuffOnAllowAddBuildingBlocks", Function = "BBIf", Where = { CompareOp = "CO_DIFFERENT_TEAM" }, Count = 1,
    Blocks = {} },
}

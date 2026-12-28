-- NOT RETAIL. BlindMonkPassive (1.0.0.132 script), Lee Sin's Flurry: each attack takes a stack off the buff the client shows (see CharScriptLeeSin.lua).
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Append = {
    { Function = BBSpellBuffRemoveStacks, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "blindmonkpassive_cosmetic", NumStacks = 1 } },
  } },
}

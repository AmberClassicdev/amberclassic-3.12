-- NOT RETAIL. The counter's tooltip: @f1@ is Siphoning Strike's bonus damage.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "DamageBonus", ValueVarTable = "CharVars", Index = 1 } },
  } },
}

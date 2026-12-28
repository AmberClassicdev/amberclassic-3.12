-- NOT RETAIL. Umbra Blades' tooltip buff: @f1@ is the heal by level.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Heal", SrcValueByLevel = { 10, 10, 10, 10, 10, 10, 18, 18, 18, 18, 18, 18, 26, 26, 26, 26, 26, 26 } } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "Heal", Index = 1 } },
  } },
}

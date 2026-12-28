-- NOT RETAIL. Dragonborn's tooltip: @f1@ is the armor and magic resistance outside Dragon Form, 5/10/15/20 at levels 1/6/11/16 (V3.9; 3.12 replays: 5, 10 and 15).
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Append = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Dragonborn", SrcValueByLevel = { 5, 5, 5, 5, 5, 10, 10, 10, 10, 10, 15, 15, 15, 15, 15, 20, 20, 20 } } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "Dragonborn", Index = 1 } },
  } },
}

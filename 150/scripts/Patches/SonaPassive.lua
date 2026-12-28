-- NOT RETAIL. Power Chord's tooltip: @f1@ is its damage by level, the numbers its attacks deal (3.12 replays: levels 1 to 16).
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Chord", SrcValueByLevel = { 13, 20, 27, 35, 43, 52, 62, 72, 82, 92, 102, 112, 122, 132, 147, 162, 177, 192 } } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "Chord", Index = 1 } },
  } },
}

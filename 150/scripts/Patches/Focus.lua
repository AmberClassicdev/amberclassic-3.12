-- NOT RETAIL. Focus (1.0.0.132 script) with the 3.12 passive: patch notes V3.8 and V3.10, the tooltip shows the Focus gained every second, 4 to 8 by level
-- (4/5/6/7/8 at levels 1/5/9/13/17 in a 3.12 replay). The passive itself is in CharScriptAshe.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "CurrentCrit" }, Count = 1, Set = { SrcValueByLevel = { 0.04, 0.04, 0.04, 0.04, 0.05, 0.05, 0.05, 0.05, 0.06, 0.06, 0.06, 0.06, 0.07, 0.07, 0.07, 0.07, 0.08, 0.08, 0.08 } } },
}

-- NOT RETAIL. InfectedCleaverMissileCast, Dr. Mundo's Q (1.0.0.132 script). Patch notes V3.6: Infected Cleaver can be cast at any health and
-- can no longer take him below 1 health. The health test is taken out; the cost (CharScriptDrMundo) goes through BBIncHealth, which stops at 1.
Patches = {
  { Global = "CanCastBuildingBlocks", Function = "BBIf", Where = { Src1Var = "Health", Src2Var = "HealthCost" }, Count = 1, Blocks = {} },
}

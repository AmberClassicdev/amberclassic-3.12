-- NOT RETAIL: written for Amberline (150/scripts/README.md). The second shot of Lightslinger lands: an attack of its own, with its own
-- critical strike, on-hit effects and life steal (wiki, October 2013).
TargetExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LucianHalf", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBLeapAttack150, Params = { AttackerVar = "Attacker", TargetVar = "Target", Extra = true } },
}

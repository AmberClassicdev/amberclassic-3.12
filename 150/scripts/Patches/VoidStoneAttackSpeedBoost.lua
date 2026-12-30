-- NOT RETAIL. VoidStoneAttackSpeedBoost (1.0.0.132 script): starts with the attack speed of the hit that adds it (VoidStone.lua).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "AttackSpeedBoost" }, Count = 1, Blocks = {
    { Function = BBRequireVar, Params = { RequiredVar = "AttackSpeedBoost", RequiredVarTable = "InstanceVars" } },
  } },
}

-- NOT RETAIL. AhriFoxFireMissile (1.0.0.132 script): its choice of the next target estimates the damage a fox-fire deals. The 3.12 spell data give
-- 40 to 140 and 0.4 of her ability power.
Patches = {
  { Global = "SpellOnMissileUpdateBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseDamage" }, Count = 1, Set = { SrcValueByLevel = { 40, 65, 90, 115, 140 } } },
  { Global = "SpellOnMissileUpdateBuildingBlocks", Function = "BBMath", Where = { DestVar = "MyAPBonus" }, Count = 1, Set = { Src2Value = 0.4 } },
}

-- NOT RETAIL. ManaBarrier (1.0.0.132 script) with the 3.12 effect: the shield stands on the bone C_BUFFBONE_GLB_CENTER_LOC (replays of 3.11, 3.12 and
-- 3.13: 160 of 160 shields, four skins); the 1.0.0.132 script names no bone.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "SteamGolemShield.troy" }, Count = 1, Set = { BoneName = "C_BUFFBONE_GLB_CENTER_LOC" } },
}

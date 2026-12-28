-- NOT RETAIL. RumbleCarpetBombMissile, The Equalizer (R) (1.0.0.132 script) with the V3.5 change: "No longer deals initial impact damage".
Patches = {
  { Global = "SpellOnMissileUpdateBuildingBlocks", Function = "BBApplyDamage", Where = { SpellDamageRatio = 0.5 }, Count = 2,
    Blocks = {} },
}

-- NOT RETAIL. JarvanIVDemacianStandardBuff, Demacian Standard (E) (1.0.0.132 script) with the V3.04 change: "Active no longer grants bonus armor".
-- JarvanDemacianStandard_shield.troy, which the older script draws on each ally the flag helps, is in none of the replays of 3.11 and 3.12 (473 of these
-- buffs given to champions, 213 flags).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "JarvanDemacianStandard_shield.troy" }, Count = 1, Blocks = {} },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncFlatArmorMod" }, Count = 1,
    Blocks = {} },
}

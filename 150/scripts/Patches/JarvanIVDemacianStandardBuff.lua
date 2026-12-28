-- NOT RETAIL. JarvanIVDemacianStandardBuff, Demacian Standard (E) (1.0.0.132 script) with the V3.04 change: "Active no longer grants bonus armor".
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncFlatArmorMod" }, Count = 1,
    Blocks = {} },
}

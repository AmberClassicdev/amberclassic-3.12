-- NOT RETAIL. Fear (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; loc_fear replaces Global_Fear, on the bone "head" (352 with Flee in the 3.12 replays, Global_Fear never).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Global_Fear.troy" }, Count = 2, Blocks = {
    { Function = "Matched", Set = { EffectName = "loc_fear.troy", BoneName = "head" } },
  } },
}

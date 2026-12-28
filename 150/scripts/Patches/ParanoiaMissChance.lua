-- NOT RETAIL. ParanoiaMissChance (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; 706 in the 3.12 replays, on the unit.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "ConsecrationAura_tar.troy" }, Count = 1, Blocks = {
    { Function = "Matched", Set = { EffectName = "fiddlesticks_dreadwarning_tar.troy", TargetObjectVar = "Owner" } },
  } },
}

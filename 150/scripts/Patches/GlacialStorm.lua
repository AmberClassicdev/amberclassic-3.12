-- NOT RETAIL. GlacialStorm, Anivia's R (1.0.0.132 script): the storm goes out with no target unit, as Riot's server sent it
-- (cryo_storm_green_team.troy: target 0, unbound, 41 of 41 in the 150/151 replays).
-- the 3.12 file of the script sets DoesntTriggerSpellCasts (Sheen, Tear of the Goddess and the like do not count this cast).
Patches = {
  { Global = "DoesntTriggerSpellCasts", Value = true },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "cryo_storm_green_team.troy" }, Set = { TargetObjectVar = "Nothing" } },
}

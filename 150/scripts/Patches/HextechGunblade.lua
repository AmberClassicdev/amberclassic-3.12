-- NOT RETAIL. HextechGunblade (1.0.0.132 script). Its cast effect has no target in Riot's 3.12 replays.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "hexTech_Gunblade_cas.troy" }, Count = 1, Set = { TargetObjectVar = "Nothing" } },
}

-- NOT RETAIL. MonkeyKingSpinToWin (1.0.0.132 script) with the effects of 3.12.
-- 3.12: monkeyking_weapon_glow_01 replaces garen_weapon_glow_01, which the 3.12 client no longer has.
-- 3.12: the Cyclone knock-up is a Knockup (33 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "garen_weapon_glow_01.troy" }, Count = 1, Set = { EffectName = "monkeyking_weapon_glow_01.troy" } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MonkeyKingSpinKnockup" }, Count = 6, Set = { BuffType = BUFF_Knockup } },
}

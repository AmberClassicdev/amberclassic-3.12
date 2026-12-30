-- NOT RETAIL. OdinSpeedShrineAura (1.0.0.132 script): the speed buff is a haste. Riot's 3.11 replays (six Crystal Scar games) send all 296 adds of
--   OdinSpeedShrineBuff with buff type 14 (BUFF_Haste), 10 seconds, 12 with Runic Affinity.
-- The ring stands on the shrine's own marker, under the ground a champion walks on (-194.2, -194.2 and -191.1 in the same games, 84 of 84, where the
-- ground is at -171.5, -180.7 and -180.2), and names no target. One offset for the three, so each is within 7 units of its replay height.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "odin_shrine_time.troy" }, Count = 2, Set = { PosHeight312 = -16, TargetObjectVar = "Nothing" } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "OdinSpeedShrineBuff" }, Set = { BuffType = BUFF_Haste } },
}

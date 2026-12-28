-- NOT RETAIL. OdinSpeedShrineAura (1.0.0.132 script): the speed buff is a haste. Riot's 3.11 replays (six Crystal Scar games) send all 296 adds of
--   OdinSpeedShrineBuff with buff type 14 (BUFF_Haste), 10 seconds, 12 with Runic Affinity.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "OdinSpeedShrineBuff" }, Set = { BuffType = BUFF_Haste } },
}

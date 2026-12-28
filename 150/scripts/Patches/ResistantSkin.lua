-- NOT RETAIL. ResistantSkin (1.0.0.132 script), Baron Nashor's own buff, in 3.12.0.258: 2.3 health per second of game time at the spawn (2.083) and 140
-- more every minute (125). Four Riot replays of 3.12.0.258: 10871.13 to 10871.26 health at 15:00 on the record's 8800, then 140 each minute, 0.375
-- regeneration each minute as in the script.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusHealth", Src2Value = 2.083 }, Set = { Src2Value = 2.3 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncPermanentStat", Where = { Stat = "IncPermanentFlatHPPoolMod", Delta = 125 }, Set = { Delta = 140 } },
}

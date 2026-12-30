-- NOT RETAIL. CamouflageStealth (1.0.0.132 script, Teemo's passive). The attack speed Teemo gets as he leaves stealth is the buff CamouflageBuff in
-- 132; Riot's 1.0.0.150 server added TeemoCamouflageStealthTT instead (150: 14 of 14, 151: 311, type 2, 3 s), whose stub has the same icon and name
-- (Spells/TeemoCamouflageStealthTT.lua).
-- 3.11 and 3.12 replays: the 40 % attack speed is there during the stealth too (233 of 326 entries, the others follow the last stealth closely).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "CamouflageBuff" },
    Set = { BuffName = "TeemoCamouflageStealthTT" } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.4 } },
  } },
}

-- NOT RETAIL. 3.12.0.258 (the 1.0.0.132 script runs): PersonalTurretAssistBonus (25 armor, 25 magic resist, 30% shown attack speed) is gone. The 3.12
-- client ships no such script and TurretAssistManager's preload table no longer names it; Riot's 3.12.0.258 replays show every lane turret at its
-- record's armor and magic resist plus this script's 150, with an attack speed of 1.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "PersonalTurretAssistBonus" }, Blocks = {} },
}

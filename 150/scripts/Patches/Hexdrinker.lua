-- NOT RETAIL. Hexdrinker's shield buff (1.0.0.132 script) in 3.12: the wait is 90 seconds, not 60 (client text of Hexdrinker and Maw of
-- Malmortius: "90 second cooldown"). Riot's 3.12 replays send HexdrinkerTimerCD again when the shield goes, as an aura (type 1), for what is
-- left of the 90 seconds (87.65 to 89.61), beside the cooldown of the item's slot.
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBMath", Where = { DestVar = "Duration" }, Set = { Src1Value = 90 } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "HexdrinkerTimerCD" }, Set = { BuffType = BUFF_Aura } },
}

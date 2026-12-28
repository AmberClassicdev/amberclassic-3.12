-- NOT RETAIL. The type of AhriSeduce in the 3.12 replays is Charm (116 adds measured).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AhriSeduce", BuffType = BUFF_Stun }, Count = 3, Set = { BuffType = BUFF_Charm } },
}

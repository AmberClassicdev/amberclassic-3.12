-- NOT RETAIL. RenektonDice (1.0.0.132 script, the second dash): the armor debuff is a BUFF_Shred (27), as after the first dash (3.12 replays, 45 of 45).
Patches = {
  { Global = "BuffOnCollisionBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RenektonSliceAndDiceDebuff" }, Count = 1, Set = { BuffType = BUFF_Shred } },
}

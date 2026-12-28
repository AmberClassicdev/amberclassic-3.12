-- NOT RETAIL. The type of MoveAway in the 3.12 replays is Knockback (35 adds measured).
-- The buff lasts 4 seconds with the channel (3.12 replays, 20 of 20).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "MoveAway", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
  { Global = "ChannelingStartBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 10 }, Count = 1, Set = { Duration = 4 } },
}

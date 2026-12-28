-- NOT RETAIL. The type of RocketGrab2 in the 3.12 replays is Knockback (22 adds measured).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "RocketGrab2", BuffType = BUFF_Stun }, Count = 3, Set = { BuffType = BUFF_Knockback } },
}

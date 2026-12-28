-- NOT RETAIL. The type of VayneCondemnMissile in the 3.12 replays is Knockback (113 adds measured).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "VayneCondemnMissile", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
}

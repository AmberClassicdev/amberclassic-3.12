-- NOT RETAIL. The type of VolibearQExtra in the 3.12 replays is Knockback (52 adds measured).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "VolibearQExtra", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
}

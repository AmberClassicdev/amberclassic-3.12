-- NOT RETAIL. Fling (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the throw is a Knockback (92 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
}

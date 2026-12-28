-- NOT RETAIL. ManaBarrierIcon (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the cooldown mark is an Aura (44 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "BuffOnPreDamageBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ManaBarrierCooldown" }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

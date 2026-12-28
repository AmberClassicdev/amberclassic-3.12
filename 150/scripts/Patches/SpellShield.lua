-- NOT RETAIL. SpellShield (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the buff is of the SpellShield type (32 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_SpellShield } },
}

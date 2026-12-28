-- NOT RETAIL. The type of NocturneShroudofDarkness in the 3.12 replays is SpellShield (22 adds measured).
-- Its Spell2 clip has no time and no lock (3.12 replays, 27 of 27).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBPlayAnimation", Where = { AnimationName = "Spell2" }, Count = 1, Set = { ScaleTime = 0, Lock = false } },
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffType = BUFF_CombatEnchancer }, Count = 1, Set = { BuffType = BUFF_SpellShield } },
}

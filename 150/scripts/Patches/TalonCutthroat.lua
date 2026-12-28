-- NOT RETAIL. The type of TalonDamageAmp in the 3.12 replays is CombatDehancer (16 adds measured).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "TalonDamageAmp", BuffType = BUFF_Aura }, Count = 1, Set = { BuffType = BUFF_CombatDehancer } },
}

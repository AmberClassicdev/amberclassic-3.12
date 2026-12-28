-- NOT RETAIL. CharScriptIrelia (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the passive part of Hiten Style is an Aura (77 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "IreliaHitenStyle" }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

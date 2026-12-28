-- NOT RETAIL. IreliaHitenStyleCharged (1.0.0.132 script) with the 3.12 behaviour.
-- 3.12: the passive part is an Aura (77 adds, replays of 3.11 and 3.12).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "IreliaHitenStyle" }, Count = 1, Set = { BuffType = BUFF_Aura } },
}

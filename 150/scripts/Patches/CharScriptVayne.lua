-- NOT RETAIL. CharScriptVayne (1.0.0.132 script).
Patches = {
  -- VayneSilveredBolts is hidden from the buff bar (3.12 replays, 6 of 6).
  { Global = "CharOnLevelUpSpellBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "VayneSilveredBolts" }, Count = 1, Set = { IsHiddenOnClient = true } },
}

-- NOT RETAIL. CharScriptTeemo (1.0.0.132 script).
Patches = {
  -- ToxicShot is hidden from the buff bar (3.12 replays, 15 of 15).
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ToxicShot" }, Count = 1, Set = { IsHiddenOnClient = true } },
}

-- NOT RETAIL. Leaving the shroud does not hold the stealth back any more (3.12 replays: back 0.36 s after); AkaliSBBuff does it for attacks and casts.
-- 3.12: a puff where she vanishes, bound to nothing, Akali as its target, each time the stealth comes on (60 of 60 in one 3.12 replay).
Patches = {
  { Global = "OnBuffDeactivateBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "AkaliHoldStealth" }, Count = 1, Blocks = {
    } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", EffectName = "temp_akalipoof2.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", PosVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}

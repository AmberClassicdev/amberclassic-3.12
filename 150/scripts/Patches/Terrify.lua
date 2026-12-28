-- NOT RETAIL. Terrify (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; terrify_tar on the target and terrify_cas on Fiddlesticks, once for each of the 40 casts of the 3.12 replays.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "terrify_tar.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Attacker", EffectName = "terrify_cas.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}

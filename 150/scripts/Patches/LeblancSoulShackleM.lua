-- NOT RETAIL. LeblancSoulShackleM (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; leblanc_shackle_indicator_ult on the victim, as the plain chain has (not seen in a replay).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "leblanc_shackle_indicator_ult.troy", Flags = 0, EffectIDVar = "Indicator312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Indicator312", EffectIDVarTable = "InstanceVars" } },
  } },
}

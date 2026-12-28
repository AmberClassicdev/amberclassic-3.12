-- NOT RETAIL. Taunt (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects: the names are those the 3.12 file preloads; loc_taunt over the head of every taunted unit, no target, beside the effect of the taunt itself; gone with the buff.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "loc_taunt.troy", Flags = 0, EffectIDVar = "Taunt312", EffectIDVarTable = "InstanceVars", BoneName = "head", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Taunt312", EffectIDVarTable = "InstanceVars" } },
  } },
}

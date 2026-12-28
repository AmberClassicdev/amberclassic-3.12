-- NOT RETAIL. Swipe (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: the sweep on the ground and on both paws, once with each cast (203 of 203).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "nidalee_cougar_swipe_cas.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "nidalee_cougar_swipepaws.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "R_BUFFBONE_GLB_HAND_LOC", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "nidalee_cougar_swipepaws.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "L_BUFFBONE_GLB_HAND_LOC", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}

-- NOT RETAIL. CassiopeiaPetrifyingGaze (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: a glow on her with each cast of Q and R (216, two games), and the gaze's own burst (12 of 12).
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_castglow.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_petrify_cas.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "C_Buffbone_Glb_Layout_Loc", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}

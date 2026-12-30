-- NOT RETAIL. CassiopeiaPetrifyingGazeSpell (1.0.0.132 script) with the effects of 3.12.
-- The 3.12 character record has this spell on R (CassiopeiaPetrifyingGaze before), and its stub preloads both effects: the glow of her casts and the
-- gaze's own burst (31 of 32 casts in the replays of 3.11, on her base skin). They stood in the script of the old name, which no slot runs.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_castglow.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "cass_skn4_petrify_cas.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "C_Buffbone_Glb_Layout_Loc", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}

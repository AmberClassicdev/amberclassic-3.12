-- NOT RETAIL. VeigarPrimordialBurst (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: Veigar laughs when the blast kills (3 kills of champions, all with it).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_DEAD }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "veigar_r_laugh.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}

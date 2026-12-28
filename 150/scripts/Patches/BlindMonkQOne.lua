-- NOT RETAIL. BlindMonkQOne (1.0.0.132 script) with the effects of 3.12.
-- 3.12 effects, from the replays of 3.11: skin 5 adds its sound on the unit marked (30 of 33).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "leesin_skin05_q_tar_sound.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
}

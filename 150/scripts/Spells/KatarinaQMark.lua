-- NOT RETAIL. Bouncing Blade's mark (1.0.0.150): 4 s on each unit the blade hits (1.0.0.145 notes). Katarina's next spell or basic attack
-- on the unit detonates it through KatarinaQMarkSpellShieldCheck. Globals and effect names are the 150 file's.
-- 3.12: Slay Belle Katarina (skin 7) has the _xmas variant in its place (3.12 replays).
OnBuffActivateBuildingBlocks = {
  {Function = BBGetSkinID, Params = {UnitVar = "Attacker", SkinIDVar = "KatarinaSkin"}},
  {Function = BBIf, Params = {Src1Var = "KatarinaSkin", Value2 = 7, CompareOp = CO_EQUAL}, SubBlocks = {
    {Function = BBSpellEffectCreate, Params = {BindObjectVar = "Owner", EffectName = "katarina_xmas_daggered.troy", Flags = 0, EffectIDVar = "Mark",
      EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false}},
  }},
  {Function = BBElse, Params = {}, SubBlocks = {
    {Function = BBSpellEffectCreate, Params = {BindObjectVar = "Owner", EffectName = "katarina_daggered.troy", Flags = 0, EffectIDVar = "Mark",
      EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false}},
  }},
}
OnBuffDeactivateBuildingBlocks = {
  {Function = BBSpellEffectRemove, Params = {EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars"}},
}
PreLoadBuildingBlocks = {
  {Function = BBPreloadParticle, Params = {Name = "katarina_daggered.troy"}},
  {Function = BBPreloadParticle, Params = {Name = "katarina_xmas_daggered.troy"}},
  {Function = BBPreloadParticle, Params = {Name = "katarina_enhanced2.troy"}},
}

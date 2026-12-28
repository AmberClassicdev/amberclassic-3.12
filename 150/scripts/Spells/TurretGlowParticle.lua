-- NOT RETAIL, Reconstruction (3.12.0.258): the client ships TurretGlowParticle with its preload table only, the two crystal effects. Riot's 3.12.0.258
-- replays: each of the 22 lane turrets of the Rift has one from the start to its death, order_turret_crystal for the blue team and chaos_turret_crystal
-- for the other, bound to the turret on the bone joint2.
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "TeamID", Value2 = TEAM_ORDER, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", BoneName = "joint2", EffectName = "order_turret_crystal.troy", Flags = 0, EffectIDVar = "Crystal", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", BoneName = "joint2", EffectName = "chaos_turret_crystal.troy", Flags = 0, EffectIDVar = "Crystal", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Crystal", EffectIDVarTable = "InstanceVars" } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "order_turret_crystal.troy" } },
  { Function = BBPreloadParticle, Params = { Name = "chaos_turret_crystal.troy" } },
}

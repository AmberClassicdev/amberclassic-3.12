-- NOT RETAIL. Arcade Hecarim's mark on the champions his Spirit of Dread drains (see HecarimW.lua). 3.11 replays, 78 marks: on champions only, made at
-- the first tick and kept while the ticks go on, gone about 0.75 s after the last. That duration is measured, not read from a file.
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "hecarim_skn4_w_debuff.troy", Flags = 0, EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", SendsCaster = true, TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars" } },
}

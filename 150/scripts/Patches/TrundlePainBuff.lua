-- NOT RETAIL. TrundlePainBuff (1.0.0.132 script) with the effects of 3.12.
-- Riot's 3.11 server (one game, 71 Chomps, 14 Subjugates): the two eyes glow with this buff (14 of 14).
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "trundle_r_glowy_eyes.troy", Flags = 0, EffectIDVar = "EyeL", EffectIDVarTable = "InstanceVars", BoneName = "Cstm_Buffbone_L_Eye", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "trundle_r_glowy_eyes.troy", Flags = 0, EffectIDVar = "EyeR", EffectIDVarTable = "InstanceVars", BoneName = "Cstm_Buffbone_R_Eye", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "EyeL", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "EyeR", EffectIDVarTable = "InstanceVars" } },
  } },
}

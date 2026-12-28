-- NOT RETAIL. EmpathizeAura (1.0.0.132 script, Morgana's passive) with the effects of 3.12.
-- 3.12: Ghost Bride Morgana (skin 5) has morgana_skin06_idle1_buf on her from her spawn and no Empathize_buf (a replay of 3.11). Server torch taken over as in
-- DarkBindingMissile.lua. The stub also preloads morgana_idle, seen in no replay: not sent.
Patches = {
  { Global = "AutoBuffActivateEffect", Value = "" },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "morgana_skin06_idle1_buf.troy", Flags = 0, EffectIDVar = "PassiveTorch312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Empathize_buf.troy", Flags = 0, EffectIDVar = "PassiveTorch312", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "PassiveTorch312", EffectIDVarTable = "InstanceVars" } },
  } },
}

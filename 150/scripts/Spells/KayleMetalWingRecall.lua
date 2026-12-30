-- NOT RETAIL. Aether Wing Kayle's recall (skin 6). 3.11 replay a7d09f5d, 13 recalls: Kayle_Metal_Recall_Sound_SR from the start of the recall (0.05 to
-- 0.25 s after it) to its end, then Kayle_Metal_Recall_Overide (11 of 13; the same when the recall is broken). The names of the three other recalls
-- are those the client's script preloads; none of them is in a replay.
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Wings", RequiredVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Wings", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "kayle_metal_recall_sound_sr.troy", Flags = 0, EffectIDVar = "Sound", EffectIDVarTable = "InstanceVars", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "Wings", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "kayle_metal_recall_sound_sr_improved.troy", Flags = 0, EffectIDVar = "Sound", EffectIDVarTable = "InstanceVars", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "Wings", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "kayle_metal_recall_sound_dom.troy", Flags = 0, EffectIDVar = "Sound", EffectIDVarTable = "InstanceVars", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "Wings", Src1VarTable = "InstanceVars", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "kayle_metal_recall_sound_dom_improved.troy", Flags = 0, EffectIDVar = "Sound", EffectIDVarTable = "InstanceVars", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Sound", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "kayle_metal_recall_overide.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
}

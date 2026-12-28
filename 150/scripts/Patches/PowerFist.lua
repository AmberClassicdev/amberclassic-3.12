-- NOT RETAIL. The type of PowerFistSlow in the 3.12 replays is Knockup (26 adds measured).
-- 3.12 effects, from the replays of 3.11: skin 7 (blitzcrank_skin08) adds four lights on the fists (30 of 30).
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "PowerFistSlow", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockup } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 7, CompareOp = CO_EQUAL }, SubBlocks = { { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "powerfist_blitzcrank_skin08.troy", Flags = 0, EffectIDVar = "Fist312_0", EffectIDVarTable = "InstanceVars", BoneName = "L_Buffbone_Cstm_Blue", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "powerfist_blitzcrank_skin08.troy", Flags = 0, EffectIDVar = "Fist312_1", EffectIDVarTable = "InstanceVars", BoneName = "R_Buffbone_Cstm_Blue", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "powerfist_blitzcrank_skin08_02.troy", Flags = 0, EffectIDVar = "Fist312_2", EffectIDVarTable = "InstanceVars", BoneName = "L_Buffbone_Cstm_Red", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } }, { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "powerfist_blitzcrank_skin08_02.troy", Flags = 0, EffectIDVar = "Fist312_3", EffectIDVarTable = "InstanceVars", BoneName = "R_Buffbone_Cstm_Red", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } } } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fist312_0", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fist312_1", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fist312_2", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fist312_3", EffectIDVarTable = "InstanceVars" } },
  } },
}

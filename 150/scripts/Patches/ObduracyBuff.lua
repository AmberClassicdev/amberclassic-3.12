-- NOT RETAIL. ObduracyBuff (1.0.0.132 script) with the 3.12 effects of Malphite's fifth skin, from replays of 3.11: Malphite_Enrage_buf on Spine, R_HAND
-- and L_HAND (43 casts of 43), where the other skins have it on the two hand bones the script names.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Malphite_Enrage_buf.troy" }, Count = 4, Blocks = {
    { Function = BBIf, Params = { Src1Var = "MalphiteSkinID", Value2 = 5, CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "MalphiteSkinID", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", TargetObjectVar = "Owner", EffectName = "Malphite_Enrage_buf.troy", BoneName = "Spine", Flags = 0,
          EffectIDVar = "Rock312Spine", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", TargetObjectVar = "Owner", EffectName = "Malphite_Enrage_buf.troy", BoneName = "R_HAND", Flags = 0,
          EffectIDVar = "Rock312R", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", TargetObjectVar = "Owner", EffectName = "Malphite_Enrage_buf.troy", BoneName = "L_HAND", Flags = 0,
          EffectIDVar = "Rock312L", EffectIDVarTable = "InstanceVars", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Rock312Spine", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Rock312R", EffectIDVarTable = "InstanceVars" } },
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Rock312L", EffectIDVarTable = "InstanceVars" } },
  } },
}

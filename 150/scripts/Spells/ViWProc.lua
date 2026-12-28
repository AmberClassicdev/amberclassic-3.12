-- NOT RETAIL: written for Amberline (150/scripts/README.md). A stack of Denting Blows. The third attack on the unit within 4 s takes the
-- stacks away, deals Effect1 percent (+ 0.02857 per bonus attack damage, the figure in Riot's own tooltip values; the record's Coefficient
-- is not used) of its maximum health, at most 300 to minions and monsters, and gives ViWShred and ViWBuff. Vault Breaker counts as an
-- attack, Assault and Battery does not (Riot).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Dents", TargetVar = "Owner", CasterVar = "Attacker", BuffName = "ViWProc" } },
  { Function = BBIf, Params = { Src1Var = "Dents", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_ArmorShred_Hit_2.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_ArmorShred_Hit_Minion_2.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBSetVarInTable, Params = { DestVar = "Mine", DestVarTable = "InstanceVars", SrcValue = 2 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_ArmorShred_Hit_1.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_ArmorShred_Hit_Minion_1.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBSetVarInTable, Params = { DestVar = "Mine", DestVarTable = "InstanceVars", SrcValue = 1 } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Mine", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Dents", TargetVar = "Owner", CasterVar = "Attacker", BuffName = "ViWProc" } },
    { Function = BBIf, Params = { Src1Var = "Dents", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Mine", DestVarTable = "InstanceVars", SrcValue = 0 } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars" } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Mine", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Ring", EffectIDVarTable = "InstanceVars" } },
  } },
}

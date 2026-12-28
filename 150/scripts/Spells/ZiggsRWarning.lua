-- Ziggs, Mega Inferno Bomb: the wait before the falling bomb is heard (see ZiggsR.lua). NOT RETAIL: written for Amberline.
-- An internal buff of ours on the landing placemarker, never sent. At its end the placemarker takes ZiggsRImpactSound as Riot's server
-- sent it (BuffAdd2 type 2, hidden, 1.0 s, caster Ziggs: 151 spectator replays, 23 of 23 casts), and a throw longer than ZiggsRBoom's
-- lights the landing zone then (Late = 1).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Late", RequiredVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Spot" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "ZiggsSkin" } },
  { Function = BBIf, Params = { Src1Var = "Late", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars" } },
    { Function = BBIf, Params = { Src1Var = "ZiggsSkin", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "Spot", EffectName = "ZiggsR_flames_green_team_pool.troy",
          EffectNameForOtherTeam = "ZiggsR_flames_red_team_pool.troy", Flags = 0, EffectIDVar = "Flames1", EffectIDVarTable = "NextBuffVars",
          EffectID2Var = "Flames2", EffectID2VarTable = "NextBuffVars",
          TargetObjectVar = "Nothing", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "Spot", EffectName = "ZiggsR_flames_green_team.troy",
          EffectNameForOtherTeam = "ZiggsR_flames_red_team.troy", Flags = 0, EffectIDVar = "Flames1", EffectIDVarTable = "NextBuffVars",
          EffectID2Var = "Flames2", EffectID2VarTable = "NextBuffVars",
          TargetObjectVar = "Nothing", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Flames1", DestVarTable = "NextBuffVars", SrcVar = "Flames1", SrcVarTable = "InstanceVars" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Flames2", DestVarTable = "NextBuffVars", SrcVar = "Flames2", SrcVarTable = "InstanceVars" } },
  } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "ZiggsRFlames",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "ZiggsRImpactSound",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
}

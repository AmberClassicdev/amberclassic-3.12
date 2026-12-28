-- NOT RETAIL. OdinOpeningBarrierParticle (1.0.0.132 script) at 3.12. The forcefields are Odin_Forcefield_blue over the Order base
-- and Odin_Forcefield_purple over the Chaos base, on no unit, turned as in the replays (six 3.11 matches of the Crystal Scar). The 132 script
-- draws a green one for the base's own team and a red one for the other, and the 3.12 client has no Odin_Forcefield_red.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = {}, Count = 4, Blocks = {} },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here312" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Front312" } },
    { Function = BBIf, Params = { Src1Var = "TeamOfOwner", Value2 = TEAM_ORDER, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBModifyPosition, Params = { PositionVar = "Front312", x = -140, y = 0, z = -990 } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "Here312", EffectName = "Odin_Forcefield_blue.troy", Flags = 0,
          EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", OrientTowardsVar = "Front312",
          SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = true, FollowsGroundTilt = false,
          FacesTarget = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBModifyPosition, Params = { PositionVar = "Front312", x = -950, y = 0, z = -300 } },
      { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", PosVar = "Here312", EffectName = "Odin_Forcefield_purple.troy", Flags = 0,
          EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Nothing", OrientTowardsVar = "Front312",
          SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = true, FollowsGroundTilt = false,
          FacesTarget = false } },
    } },
  } },
}

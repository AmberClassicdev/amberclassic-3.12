-- NOT RETAIL: written for Amberline (150/scripts/README.md). Living Shadow's second cast: Zed and the shadow trade places. The slot goes
-- back to ZedShadowDash with what is left of its cooldown.
SelfExecuteBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "ZedWFlight", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "ZedWSwap", DestVarTable = "CharVars", SrcValue = 1 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
        Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedWShadowBuff",
        InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
      { Function = BBSetVarInTable, Params = { DestVar = "Mine", SrcVar = "Shadow" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Found", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "ZedPos" } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Mine", PositionVar = "ShadowPos" } },
      { Function = BBTeleportToPosition, Params = { OwnerVar = "Owner", CastPositionName = "ShadowPos" } },
      { Function = BBTeleportToPosition, Params = { OwnerVar = "Mine", CastPositionName = "ZedPos" } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
      { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneSwap.troy", BindObjectVar = "Nothing",
            PosVar = "ZedPos", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneSwap.troy", BindObjectVar = "Nothing", PosVar = "ZedPos",
            TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
      { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneSwap.troy", BindObjectVar = "Nothing",
            PosVar = "ShadowPos", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneSwap.troy", BindObjectVar = "Nothing", PosVar = "ShadowPos",
            TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedWHandler", ResetDuration = 0 } },
}

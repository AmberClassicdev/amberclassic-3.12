-- NOT RETAIL: written for Amberline (150/scripts/README.md). Living Shadow's second cast: Zed and the shadow trade places. The slot goes
-- back to ZedShadowDash with what is left of its cooldown. Riot's castable bit of the slot (three 3.12 replays) is
-- clear while the shadow is more than about 1130 away; a press during its flight is kept for the landing.
CanCastBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = false } },
  { Function = BBIf, Params = { Src1Var = "ZedWFlight", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = true } },
  } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
      Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedWShadowBuff",
      InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Shadow", PointVar = "FromHere", DestVar = "Distance" } },
    { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 1130, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = true } },
    } },
  } },
}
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
            PosVar = "ZedPos", PosHeight312 = 0, TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneSwap.troy", BindObjectVar = "Nothing", PosVar = "ZedPos", PosHeight312 = 0,
            TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
      { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneSwap.troy", BindObjectVar = "Nothing",
            PosVar = "ShadowPos", PosHeight312 = 0, TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneSwap.troy", BindObjectVar = "Nothing", PosVar = "ShadowPos", PosHeight312 = 0,
            TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ZedWHandler", ResetDuration = 0 } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). The shadow of Death Mark: announced for 4.5 s, gone after about 4.3 (Riot,
-- 5.24 to 5.46 s after the cast). The arrow from Zed to it: Riot shows NEARB while he can swap and is within 930, MED up to 1130, FAR
-- beyond or when he cannot swap (6000 effects of the 3.12 replays). It dies with him (Riot, 29 shadows of 29).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetVarInTable, Params = { DestVar = "Over", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Link", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Attacker", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Over", DestVarTable = "InstanceVars", SrcValue = 1 } },
  } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Age", Value2 = 4.25, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Over", DestVarTable = "InstanceVars", SrcValue = 1 } },
  } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "FromHere" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "FromHere", DestVar = "Distance" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 3 } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Attacker", AttackerVar = "Attacker", BuffName = "ZedR2" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 1 } },
    { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 930, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 2 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 1130, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Want", SrcValue = 3 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Over", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Want", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Shown", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBUpdateCanCast, Params = { TargetVar = "Attacker" } },
        { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Link", EffectIDVarTable = "InstanceVars" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_ShadowIndicatorNEARBloop.troy", BindObjectVar = "Attacker",
            TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Link", EffectIDVarTable = "InstanceVars",
            SpecificUnitOnlyVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = true, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = true } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Want", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Shown", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = 2 } },
        { Function = BBUpdateCanCast, Params = { TargetVar = "Attacker" } },
        { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Link", EffectIDVarTable = "InstanceVars" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_ShadowIndicatorMED.troy", BindObjectVar = "Attacker",
            TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Link", EffectIDVarTable = "InstanceVars",
            SpecificUnitOnlyVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = true, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = true } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Want", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Shown", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Shown", DestVarTable = "InstanceVars", SrcValue = 3 } },
        { Function = BBUpdateCanCast, Params = { TargetVar = "Attacker" } },
        { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Link", EffectIDVarTable = "InstanceVars" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_ShadowIndicatorFAR.troy", BindObjectVar = "Attacker",
            TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Link", EffectIDVarTable = "InstanceVars",
            SpecificUnitOnlyVar = "Attacker", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = true, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = true } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Link", EffectIDVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "ShadowPos" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_StormBlade_CloneDeath.troy", BindObjectVar = "Nothing",
        PosVar = "ShadowPos", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
        UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
        SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Zed_CloneDeath.troy", BindObjectVar = "Nothing", PosVar = "ShadowPos",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBSpellOffsetUnit312, Params = { OwnerVar = "Attacker", SlotNumber = 0, UnitVar = "Owner", State = false } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetNoRender } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 1000000,
      DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBUpdateCanCast, Params = { TargetVar = "Attacker" } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). Blinding Assault (Q), 3.12.0.258: QuinnQMissile leaves 0.25 s after the cast
-- (Riot), aimed at the point of the cast, 800 ahead at most (66 casts of 66), and bursts on the first enemy it meets. The buff of the same name is the blind.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Away" } },
  { Function = BBIf, Params = { Src1Var = "Away", Value2 = 800, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 800, OffsetAngle = 0, PositionVar = "TargetPos" } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "QuinnQStruck", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_Miss.troy", BindObjectVar = "Owner",
        BoneName = "C_BUFFBONE_GLB_HEAD_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars",
        SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_Miss_Minion.troy", BindObjectVar = "Owner",
        BoneName = "C_BUFFBONE_GLB_HEAD_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars",
        SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
  } },
  { Function = BBIncStat, Params = { Stat = IncFlatMissChanceMod, TargetVar = "Owner", Delta = 1 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMissChanceMod, TargetVar = "Owner", Delta = 1 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

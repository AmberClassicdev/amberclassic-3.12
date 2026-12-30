-- NOT RETAIL: written for Amberline (150/scripts/README.md). Super Mega Death Rocket! (R), 3.12.0.258: JinxR is cast in the same frame,
-- with its own 0.6 s (six games of 3.12, 55 casts). It is aimed at the point of the cast up to about 1100 units (22 of 22), 1050 ahead
-- beyond (33 of 33); it flies its full range either way.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Away" } },
  { Function = BBIf, Params = { Src1Var = "Away", Value2 = 1100, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1050, OffsetAngle = 0, PositionVar = "TargetPos" } },
  } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "JinxRFrom", PositionVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "JinxRocket", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_R_Cas.troy", BindObjectVar = "Owner",
      BoneName = "Cstm_Buffbone_Rocket_Launcher", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}

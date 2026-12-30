-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zap! (W), 3.12.0.258: JinxWMissile is cast in the same frame, with its own 0.6
-- s, and the beam shows the line (six games of 3.12, 352 casts). The bolt is aimed at the point of the cast, whose height it takes: 310
-- casts of 310 up to 1390 units; the 42 from 1407 on are aimed 1350 units ahead. It flies its full range either way.
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Reach" } },
  { Function = BBIf, Params = { Src1Var = "Reach", Value2 = 1400, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1350, OffsetAngle = 0, PositionVar = "TargetPos" } },
  } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_W_Beam.troy", BindObjectVar = "Nothing", PosVar = "Owner",
      TargetObjectVar = "Owner", OrientTowardsVar = "TargetPos", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = true } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_W_Cas.troy", BindObjectVar = "Owner", BoneName = "Pistol",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 6, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}

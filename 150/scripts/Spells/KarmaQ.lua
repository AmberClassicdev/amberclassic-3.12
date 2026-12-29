-- NOT RETAIL: written for Amberline (150/scripts/README.md). Inner Flame (Q), 3.12.0.258, and the haste of Inspire, which Riot names
-- KarmaQ. The missile leaves at the end of the cast and flies its whole range, 1050 at every rank and 950 with Mantra: Riot sends both
-- at level one (207 of 207), which is the first entry of their range table; with Mantra it is KarmaQMissileMantra and Mantra ends as it
-- leaves (Riot).
SelfExecuteBuildingBlocks = {
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "KarmaMantra" }, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRange", SpellName = "KarmaQMissileMantra" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0,
        PositionVar = "End" } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "End", EndPosVar = "End",
        OverrideCastPosition = false, SlotNumber = 3, SlotType = ExtraSlots, OverrideForceLevel = 1,
        OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
        UpdateAutoAttackTimer = false } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "KarmaMantra", ResetDuration = 0 } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRange", SpellName = "KarmaQMissile" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0,
        PositionVar = "End" } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "End", EndPosVar = "End",
        OverrideCastPosition = false, SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 1,
        OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
        UpdateAutoAttackTimer = false } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Haste", RequiredVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_shieldspeed_buf.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste",
      DeltaVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

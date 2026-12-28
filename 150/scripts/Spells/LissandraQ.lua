-- NOT RETAIL: written for Amberline (150/scripts/README.md). Ice Shard (Q), 3.12.0.258: the spear (LissandraQMissile) leaves 0.25 s after
-- the cast toward the point, from 675 on toward 675 (Riot).
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Distance" } },
  { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 675, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 675, OffsetAngle = 0, PositionVar = "TargetPos" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcValue = 675 } },
  } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "LissandraQFrom", PositionVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "LissandraQStruck", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = false, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}

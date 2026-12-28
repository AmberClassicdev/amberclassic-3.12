-- NOT RETAIL: written for Amberline (150/scripts/README.md). Ardent Blaze (W), 3.12.0.258: LucianWMissile leaves after the cast time (Riot:
-- 0.3 s) and flies 1000 units.
-- The shot leaves with the cast frame and goes out as its missile alone (85 of 85 in the 3.11 to 3.13 replays, no cast answer).
CanCastBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = true } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR" }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "LucianWFrom", PositionVarTable = "CharVars" } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 1000, OffsetAngle = 0, PositionVar = "LucianWTo",
      PositionVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "LucianWDone", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "LucianWTo", PosVarTable = "CharVars",
      EndPosVar = "LucianWTo", EndPosVarTable = "CharVars", OverrideCastPosition = false, SlotNumber = 8, SlotType = ExtraSlots,
      OverrideForceLevel = 0, OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true,
      UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

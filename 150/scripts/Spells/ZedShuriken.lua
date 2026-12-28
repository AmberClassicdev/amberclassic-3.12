-- NOT RETAIL: written for Amberline (150/scripts/README.md). Razor Shuriken (Q), 3.12.0.258. Zed throws ZedShurikenMisOne; the shadow of
-- Living Shadow throws ZedShurikenMisTwo and the one of Death Mark ZedShurikenMisThree, from where they stand to the same point (Riot:
-- extra slot 0 is renamed before each throw of a shadow). A shuriken thrown while Living Shadow is still in flight is not repeated when the
-- shadow lands (Riot: no such throw in 11 games).
SelfExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZedQFirst1", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBSetVarInTable, Params = { DestVar = "ZedQEnergy", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
      Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedWShadowBuff",
      InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Shadow", PositionVar = "ShadowPos" } },
    { Function = BBFaceDirection, Params = { TargetVar = "Shadow", LocationVar = "TargetPos" } },
    { Function = BBSetSpell, Params = { SlotNumber = 0, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
        SpellName = "ZedShurikenMisTwo", TargetVar = "Owner" } },
    { Function = BBSetVarInTable, Params = { DestVar = "ZedQFirst2", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
        OverrideCastPosition = true, OverrideCastPosVar = "ShadowPos", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 0,
        OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
        ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
      Flags = "AffectFriends AffectMinions AffectUntargetable ", IteratorVar = "Shadow", BuffNameFilter = "ZedRShadowBuff",
      InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Shadow", PositionVar = "ShadowPos" } },
    { Function = BBFaceDirection, Params = { TargetVar = "Shadow", LocationVar = "TargetPos" } },
    { Function = BBSetSpell, Params = { SlotNumber = 0, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
        SpellName = "ZedShurikenMisThree", TargetVar = "Owner" } },
    { Function = BBSetVarInTable, Params = { DestVar = "ZedQFirst3", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
        OverrideCastPosition = true, OverrideCastPosVar = "ShadowPos", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 0,
        OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
        ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos",
      OverrideCastPosition = false, SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
}

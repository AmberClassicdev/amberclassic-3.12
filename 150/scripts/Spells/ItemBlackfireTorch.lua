-- NOT RETAIL. Blackfire Torch. Client text of 3.12: "[client text]" The missile and its effect are
-- Spells/ItemBlackfireTorchSpell.lua.
CastingBreaksStealth = true
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = false
TargetExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemBlackfireTorch", Src = 60 } },
  { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "ItemBlackfireTorchSpell", TargetVar = "Owner" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Target", PosVar = "Target", EndPosVar = "Target",
      OverrideCastPosition = false, SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

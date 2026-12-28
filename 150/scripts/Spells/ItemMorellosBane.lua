-- NOT RETAIL. Mikael's Crucible. Client text of 3.12: "[client text]" The missile is
-- Spells/ItemMorellosBaneSpell.lua.
CastingBreaksStealth = true
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = false
TargetExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemMorellosBane", Src = 180 } },
  { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "ItemMorellosBaneSpell", TargetVar = "Owner" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Target", PosVar = "Target", EndPosVar = "Target",
      OverrideCastPosition = false, SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
      FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
}

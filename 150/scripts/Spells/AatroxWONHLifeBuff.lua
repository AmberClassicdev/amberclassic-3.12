-- NOT RETAIL: written for Amberline (150/scripts/README.md). The next attack is the third.
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 3, CancelAttack = false,
      AutoAttackSpellLevel = 1 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
}

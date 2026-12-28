-- NOT RETAIL: written for Amberline (150/scripts/README.md). Double Strike is ready for 4 s: his next attack is MasterYiDoubleStrike, extra
-- slot 0. The attack that readied it is ended (Riot).
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 0, CancelAttack = true,
      AutoAttackSpellLevel = 1 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
}

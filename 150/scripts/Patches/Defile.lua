-- NOT RETAIL. Defile (1.0.0.132 script). Patch notes V3.10: "Fixed a bug where cooldown reduction allowed it to be rapidly toggled, increasing its damage
-- output": switching it on deals its damage at once. The 3.12 record gained Effect3 = 0.5 with that patch, the same as its cooldown; the half second
-- is therefore set whatever the cooldown reduction. That Effect3 is that time is a deduction.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Append = {
    { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, SlotNumber = 2, Src = 0.5, BroadcastEvent = false } },
  } },
}

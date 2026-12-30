-- NOT RETAIL. The stasis of Wooglet's Witchcap (3090) in 3.12: the 3.12 client has this buff with its own icon, and Riot's server sent it for every
-- use of the item (41 of 41, replays of 3.11 to 3.13). What it does is ZhonyasRingShield of the 1.0.0.132 scripts.
OnBuffActivateBuildingBlocks = {
  { Function = BBPauseAnimation, Params = { UnitVar = "Owner", Pause = true } },
  { Function = BBDestroyMissileForTarget, Params = { TargetVar = "Owner" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
  { Function = BBSealSpellSlot, Params = { SpellSlot = 0, SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, TargetVar = "Owner", State = true } },
  { Function = BBSealSpellSlot, Params = { SpellSlot = 1, SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, TargetVar = "Owner", State = true } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetInvulnerable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetStunned } },
  { Function = BBSealSpellSlot, Params = { SpellSlot = 0, SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, TargetVar = "Owner", State = false } },
  { Function = BBSealSpellSlot, Params = { SpellSlot = 1, SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, TargetVar = "Owner", State = false } },
  { Function = BBPauseAnimation, Params = { UnitVar = "Owner", Pause = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetStunned } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSealSpellSlot, Params = { SpellSlot = 0, SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, TargetVar = "Owner", State = true } },
  { Function = BBSealSpellSlot, Params = { SpellSlot = 1, SpellbookType = SPELLBOOK_SUMMONER, SlotType = SpellSlots, TargetVar = "Owner", State = true } },
}

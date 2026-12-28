-- NOT RETAIL: written for Amberline (150/scripts/README.md). Tag Team (R), 3.12.0.258. Quinn becomes Valor in the cast's own frame
-- (CharScriptQuinn adds QuinnRtimeout, Riot). The cooldown runs from Skystrike.
SelfExecuteBuildingBlocks = {
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 3, Src = 0, BroadcastEvent = false, ReadyVoice312 = false } },
}

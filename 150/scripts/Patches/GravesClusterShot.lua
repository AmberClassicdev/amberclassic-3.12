-- NOT RETAIL. GravesClusterShot (1.0.0.132 script): the extra slot of the fourth missile (GravesClusterShotSoundMissile) is named at every Buckshot, as in
-- the recorded matches (1 070 Buckshots of 1 076 in the 3.11 to 3.13 replays send that slot name). The jungle buffs that change hands use the same slot
-- (BlessingoftheLizardElder, CrestoftheAncientGolem): after one, the cast found the buff's spell there and the last two pellets never left.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellCast", Where = { SlotNumber = 7 }, Count = 1, Before = {
    { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION, SpellName = "GravesClusterShotSoundMissile", TargetVar = "Owner" } },
  } },
}

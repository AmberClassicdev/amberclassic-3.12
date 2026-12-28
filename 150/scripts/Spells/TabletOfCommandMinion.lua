-- NOT RETAIL. TabletOfCommandMinion, the aura of Banner of Command on an allied minion or pet (3.12 client text: 15% increased damage). It
-- is a rise of the attack damage and ability power, so only what grows with them counts, first of all the basic attacks (wiki, 2013).
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PersistsThroughDeath = true
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentPhysicalDamageMod, TargetVar = "Owner", Delta = 0.15 } },
  { Function = BBIncStat, Params = { Stat = IncPercentMagicDamageMod, TargetVar = "Owner", Delta = 0.15 } },
}

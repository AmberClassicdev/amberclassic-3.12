-- NOT RETAIL. ItemMiraclePermanentBlessing, what Eleisa's Miracle leaves once consumed (3.12 client text: +10 Health Regen and +15 Mana
-- Regen per 5 seconds, the item's own record, and the shorter summoner spells of ItemSummonerCooldown.cs).
CastingBreaksStealth = true
DoesntBreakShields = false
DoesntTriggerSpellCasts = false
IsDamagingSpell = true
NotSingleTargetSpell = true
PersistsThroughDeath = true
NonDispellable = true
BuffTextureName = "3173_Eleisas_Miracle.dds"
BuffName = "ItemMiraclePermanentBlessing"
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 2.0 } },
  { Function = BBIncFlatPARRegenMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", Delta = 3.0 } },
}

-- NOT RETAIL. ItemBansheesVeilRegen, the health regeneration of Banshee's Veil (3.12 client text: 45 per 5 seconds). Riot's 3.12 replays:
-- 10 seconds at most.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 9.0 } },
}

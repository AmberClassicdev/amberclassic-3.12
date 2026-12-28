-- NOT RETAIL. ItemSpectreCowlRegen, the health regeneration of Spectre's Cowl (3.12 client text: 15 per 5 seconds). Riot's 3.12 replays: 10
-- seconds at most.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 3.0 } },
}

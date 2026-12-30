-- NOT RETAIL. SummonerBoost (Cleanse, 1.0.0.132 script): it clears the buffs of Exhaust, which have new names in 3.12 (SummonerExhaustSlow,
--   SummonerExhaustDebuff). Its figures (65%, 3 seconds, 210 seconds of cooldown) are those of the 1.0.0.132 script; the 3.12 client text
--   gives the first two. In a 3.11 to 3.13 replay (Vayne, five casts) the
--   buff lasts 4 seconds with Summoner's Resolve and the tenacity is 0.65, a stat that the shared rule of APBonusDamageToTowers.lua reads.
Patches = {
  { Global = "BuffOnAllowAddBuildingBlocks", Value = {} },
  { Global = "BuffOnUpdateStatsBuildingBlocks", New = true, Value = {
    { Function = BBIncStat, Params = { Stat = IncPercentHardnessMod, TargetVar = "Owner", Delta = 0.65 } },
  } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffClear", Where = { BuffName = "ExhaustSlow" }, Set = { BuffName = "SummonerExhaustSlow" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffClear", Where = { BuffName = "ExhaustDebuff" }, Set = { BuffName = "SummonerExhaustDebuff" } },
}

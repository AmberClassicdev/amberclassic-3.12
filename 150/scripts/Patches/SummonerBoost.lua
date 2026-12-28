-- NOT RETAIL. SummonerBoost (Cleanse, 1.0.0.132 script): it clears the buffs of Exhaust, which have new names in 3.12 (SummonerExhaustSlow,
--   SummonerExhaustDebuff). Its figures (65%, 3 seconds, 210 seconds of cooldown) are those of the 1.0.0.132 script; the 3.12 client text
--   gives the first two. No replay shows the spell.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffClear", Where = { BuffName = "ExhaustSlow" }, Set = { BuffName = "SummonerExhaustSlow" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffClear", Where = { BuffName = "ExhaustDebuff" }, Set = { BuffName = "SummonerExhaustDebuff" } },
}

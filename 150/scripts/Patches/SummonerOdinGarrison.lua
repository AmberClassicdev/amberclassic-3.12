-- NOT RETAIL. SummonerOdinGarrison (1.0.0.132 script): the splash damage of the garrisoned turret belongs to Summoner's Wrath in 3.12
--   (client text of mastery 511: "[client text]") and not to Summoner's Resolve any more. No
--   replay shows the spell.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBIf", Where = { Src1Var = "defensiveMastery" }, Set = { Src1Var = "offensiveMastery" } },
}

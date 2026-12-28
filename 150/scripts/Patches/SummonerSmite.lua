-- NOT RETAIL. SummonerSmite (1.0.0.132 script) at its 3.12 figures. Patch notes V1.0.0.153: "Damage increased to 490-1000 from 445-870",
--   460 + 30 per level. The numbers of the tooltip and the cooldowns are those of the 3.12 replays (summoner slots, all masteries). The 10
--   gold of Summoner's Resolve were seen too.
Patches = {
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusDamage", Src2Value = 25 }, Set = { Src2Value = 30 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { Src1Var = "BonusDamage", Src2Value = 420 }, Set = { Src2Value = 460 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusDamage", Src2Value = 25 }, Set = { Src2Value = 30 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { Src1Var = "BonusDamage", Src2Value = 420 }, Set = { Src2Value = 460 } },
}

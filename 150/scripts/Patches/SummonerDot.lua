-- NOT RETAIL. SummonerDot (Ignite, 1.0.0.132 script) at its 3.12 figures. Patch notes V1.0.0.152, Summoner Spells: "Cooldown increased to
--   210 seconds from 180". The numbers of the tooltip and the cooldowns are those of the 3.12 replays (summoner slots, all masteries).
-- CastingBreaksStealth is a global of the release's own stub of this script. Patch notes V1.0.0.139: "Ignite and Promote now break stealth
--   when cast."
Patches = {
  { Global = "CastingBreaksStealth", Value = true, New = true },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 180 }, Set = { SrcValue = 210 } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBMath", Where = { DestVar = "BaseCooldown", Src1Value = 180 }, Set = { Src1Value = 210 } },
}

-- NOT RETAIL. SummonerHeal (1.0.0.132 script) at its 3.12 figures. The 3.12 client text (game_spell_description_SummonerHeal): "[client text]", 75 + 15 per level. Patch notes V1.0.0.152, Summoner
--   Spells: "Health restored per level reduced to 15 from 25", "Amount allies are healed for increased to 100% from 50%", "Cooldown
--   increased to 300 seconds from 270", "Summoner's Resolve now increases your champion's max health by 5 per level instead of increasing
--   the Heal amount by 10%" (Patches/APBonusDamageToTowers.lua).
-- The numbers of the tooltip and the cooldowns are those of the 3.12 replays (summoner slots, all masteries). The second number is 5 x the
--   level, with or without the mastery. SummonerHealCheck lasts 35 seconds on the replays (patch notes V1.0.0.136). The half amount an ally
--   under it receives: 3.12 client text game_buff_tooltip_HealCheck, "[client text]".
Patches = {
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusHeal", Src2Value = 25 }, Set = { Src2Value = 15 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { Src1Var = "BonusHeal", Src2Value = 140 }, Set = { Src2Value = 75 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { Src1Var = "TotalHeal", Src2Value = 1.1 }, Set = { Src2Value = 1 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { DestVar = "BonusHeal", Src2Value = 25 }, Set = { Src2Value = 15 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { Src1Var = "BonusHeal", Src2Value = 140 }, Set = { Src2Value = 75 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { Src1Var = "TotalHeal", Src2Value = 1.1 }, Set = { Src2Value = 1 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBMath", Where = { Src1Var = "TotalHeal", DestVar = "SecondaryHeal" }, Set = { Src2Value = 1 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBMath", Where = { Src1Var = "TotalHeal", DestVar = "SecondaryHeal" }, Set = { Src1Var = "OwnerLevel", Src2Value = 5 } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "BaseCooldown", SrcValue = 270 }, Set = { SrcValue = 300 } },
  { Global = "AdjustCooldownBuildingBlocks", Function = "BBMath", Where = { DestVar = "BaseCooldown", Src1Value = 270 }, Set = { Src1Value = 300 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "SummonerHealCheck", Duration = 25 }, Set = { Duration = 35 } },
}

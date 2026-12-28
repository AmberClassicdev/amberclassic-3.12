-- NOT RETAIL. SummonerExhaust (1.0.0.132 script) at its 3.12 figures. Patch notes V1.0.0.152, Summoner Spells: "Now reduces attack speed by
--   50%", "Movement speed reduction reduced to 30% from 40%", "Now reduces all damage dealt by 30% from 70% for attacks and 30% from
--   abilities/items".
-- 3.12 replays: the buffs are SummonerExhaustSlow (slow), SummonerExhaust (type 27, BUFF_Shred) and, with Summoner's Wrath,
--   SummonerExhaustDebuff (hidden, -10 Armor and Magic Resist); the attack speed is multiplied by 0.5, and the tooltip gets the cooldown,
--   30 and 50.
Patches = {
  { Global = "BuffName", Value = "SummonerExhaustDebuff" },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "MoveSpeedMod", SrcValue = -0.4 }, Set = { SrcValue = -0.3 } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ExhaustSlow" }, Set = { BuffName = "SummonerExhaustSlow" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "SummonerExhaust" }, Set = { BuffType = BUFF_Shred } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ExhaustDebuff" }, Set = { BuffName = "SummonerExhaustDebuff" } },
  { Global = "BuffOnPreDealDamageBuildingBlocks", Function = "BBMath", Where = { Src2Value = 0.3 }, Set = { Src2Value = 0.7 } },
  { Global = "BuffOnPreDealDamageBuildingBlocks", Function = "BBMath", Where = { Src2Value = 0.65 }, Set = { Src2Value = 0.7 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeAttackSpeedMod, TargetVar = "Owner", Delta = -0.5 } },
  } },
  { Global = "SpellUpdateTooltipBuildingBlocks", Append = {
    { Function = BBSetVarInTable, Params = { DestVar = "ExhaustShare", SrcValue = 30 } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ExhaustShare", Index = 2, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
    { Function = BBSetVarInTable, Params = { DestVar = "ExhaustAttackSpeed", SrcValue = 50 } },
    { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ExhaustAttackSpeed", Index = 3, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
  } },
}

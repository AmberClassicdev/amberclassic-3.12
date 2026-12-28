-- NOT RETAIL. Two altars held (1.0.0.150, the new Twisted Treeline): the tier the team's champions carry while their team holds both
-- altars (TwistedTreelineScript). Tooltip game_buff_tooltip_TreelineMasterBuffT2: "[client text]". "When two altars are captured it will also grant +10% attack damage and ability power" (LoL wiki, page
-- Altar, revision of 12 November 2012). The percentages are of the total, as the client's stat modifiers apply them
-- (IncPercentPhysicalDamageMod, IncPercentMagicDamageMod).
-- 3.12.0.258's tooltip: "+3 Gold per Kill" (V1.0.0.151 lowered the 4 above). Its "+10% Bonus Attack Damage" leaves the base out: the
-- engine's percentage is of the total, so a flat -0.1 x base, added after it, takes the base's share back.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "BaseAD" } },
  { Function = BBMath, Params = { Src1Var = "BaseAD", Src1Value = 0, Src2Value = -0.1, DestVar = "BaseShare", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", DeltaVar = "BaseShare", Delta = 0 } },
  { Function = BBIncStat, Params = { Stat = IncPercentPhysicalDamageMod, TargetVar = "Owner", Delta = 0.1 } },
  { Function = BBIncStat, Params = { Stat = IncPercentMagicDamageMod, TargetVar = "Owner", Delta = 0.1 } },
}
BuffOnKillBuildingBlocks = {
  { Function = BBIncGold, Params = { TargetVar = "Owner", Delta = 3 } },
}

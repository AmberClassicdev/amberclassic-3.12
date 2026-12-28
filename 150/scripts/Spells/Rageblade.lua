-- NOT RETAIL. Rageblade, a stack of Guinsoo's Rageblade (3.12 client text: 4% attack speed and 4 ability power).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.04 } },
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 4 } },
}

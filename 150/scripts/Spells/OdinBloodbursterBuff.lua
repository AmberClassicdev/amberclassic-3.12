-- NOT RETAIL. OdinBloodbursterBuff, a stack of Sanguine Blade (3.12 client text: 6 attack damage and 1% life steal).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 6 } },
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", Delta = 0.01 } },
}

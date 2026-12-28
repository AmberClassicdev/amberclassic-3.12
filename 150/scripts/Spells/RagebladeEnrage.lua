-- NOT RETAIL. RagebladeEnrage, Guinsoo's Rageblade below half health (3.12 client text: 20% attack speed, 10% life steal, 10% spell vamp).
AutoBuffActivateEffect2 = "summoner_battlecry.troy"
AutoBuffActivateEffect3 = "summoner_battlecry_oc.troy"
AutoBuffActivateEffect4 = "TEMP_ItemRagebladeEnrage.troy"
AutoBuffActivateAttachBoneName4 = "BUFFBONE_GLB_WEAPON_1"
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.2 } },
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", Delta = 0.1 } },
  { Function = BBIncStat, Params = { Stat = IncPercentSpellVampMod, TargetVar = "Owner", Delta = 0.1 } },
}

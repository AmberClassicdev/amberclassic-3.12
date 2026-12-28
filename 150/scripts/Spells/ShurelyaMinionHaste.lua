-- NOT RETAIL. Shurelya's Reverie on allied minions: the 3.12 client has this buff of its own beside the champions' Haste. +40% movement
-- speed for 3 seconds, as for the champions.
AutoBuffActivateEffect = "Global_Haste.troy"
AutoBuffActivateAttachBoneName = "root"
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0.4 } },
}

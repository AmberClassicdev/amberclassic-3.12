-- NOT RETAIL. The active of Youmuu's Ghostblade (Spells/YoumusBlade.lua). The effects are the ones the 3.12 client's own stub of the script
-- names.
AutoBuffActivateEffect = "spectral_fury_activate.troy"
AutoBuffActivateEffect2 = "SpectralFury_wpn_new.troy"
AutoBuffActivateAttachBoneName2 = "R_hand"
AutoBuffActivateEffect3 = "spectral_fury_activate_speed.troy"
AutoBuffActivateAttachBoneName3 = "root"
AutoBuffActivateEffect4 = "SpectralFury_wpn_new.troy"
AutoBuffActivateAttachBoneName4 = "L_hand"
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0.2 } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0.4 } },
}

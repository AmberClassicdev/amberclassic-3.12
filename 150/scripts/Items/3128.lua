-- NOT RETAIL. Deathfire Grasp (3.12). Client text of 3.12: "+10% Cooldown Reduction" (not unique). The active is Spells/DeathfireGrasp.lua.
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
}

-- NOT RETAIL. RallyingBannerAuraFriend, the aura of Zeke's Herald (3.12 client text: +10% Life Steal and +20 Attack Damage).
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "RallyingBanner_itm.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Aura", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Aura", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", Delta = 0.1 } },
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 20 } },
}

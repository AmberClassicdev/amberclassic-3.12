-- NOT RETAIL. EmblemOfValorParticle, the aura of Emblem of Valor (3.12 client text: +7 Health Regen per 5 seconds) on the holder.
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "RallyingBanner_itm.troy", BindObjectVar = "Owner", TargetObjectVar = "Target",
      Flags = 0, EffectIDVar = "Aura", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Aura", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 1.4 } },
}

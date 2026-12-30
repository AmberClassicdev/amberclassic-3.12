-- NOT RETAIL. CatalystHeal, Valor's Reward of Catalyst the Protector and Rod of Ages (3.12 client text: 150 health and 200 mana over 8
-- seconds). 3.11 to 3.13 replays: regeneration in the hero's statistics, 18.75 health and 25 mana a second while the buff lasts, not sixteen parts.
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "env_manaheal.troy", BindObjectVar = "Owner", TargetObjectVar = "Target",
      Flags = 0, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 18.75 } },
  { Function = BBIncFlatPARRegenMod, Params = { PARType = PAR_MANA, TargetVar = "Owner", Delta = 25 } },
}

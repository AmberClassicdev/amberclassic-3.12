-- NOT RETAIL: written for Amberline (150/scripts/README.md). Perseverance at work: 0.4 percent of his maximum health per second as health
-- regeneration (Riot: the regeneration stat goes from 1.94 to 4.912 at 743 maximum health).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "garen_base_p_heal.troy", BindObjectVar = "Owner", BoneName = "root",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.004, DestVar = "Regen", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Regen" } },
}
BuffOnDeathBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow", EffectIDVarTable = "InstanceVars" } },
}

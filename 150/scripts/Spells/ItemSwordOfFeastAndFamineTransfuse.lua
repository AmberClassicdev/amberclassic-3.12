-- NOT RETAIL. The missile that brings the health back to the user of Blade of the Ruined King.
DoesntTriggerSpellCasts = false
IsDamagingSpell = true
NotSingleTargetSpell = false
TargetExecuteBuildingBlocks = {
  { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "FeastHeal",
      DeltaVarTable = "CharVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "VampHeal.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner", Flags = 0,
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}

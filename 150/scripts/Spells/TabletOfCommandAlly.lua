-- NOT RETAIL. TabletOfCommandAlly, the aura of Banner of Command on the allies (3.12 client text: +10 Health Regen per 5 seconds).
-- Reconstruction: a buff of 1.2 seconds, as the other auras; no 3.12 replay shows the item.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PersistsThroughDeath = true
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
  { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 2.0 } },
}

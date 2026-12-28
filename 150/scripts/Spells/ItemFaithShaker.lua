-- NOT RETAIL. Ohmwrecker. Client text of 3.12: "[client text]" The radius, 950, is the record's
-- CastRadius. Every enemy turret in reach is stopped (wiki, October 2013: "if there are 2 turrets in range, both are affected").
-- AffectUntargetable: the flags of the missile's record name it, so a turret still protected by the one in front of it is stopped too.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemFaithShaker", Src = 120 } },
  { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "ItemFaithShakerFreezeParticle", TargetVar = "Owner" } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 950,
      Flags = "AffectEnemies AffectTurrets AffectUntargetable ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Owner", BuffName = "ItemFaithShakerCooldown" }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", BuffName = "ItemFaithShakerCooldown" }, SubBlocks = {
        { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Unit", PosVar = "Unit", EndPosVar = "Unit",
            OverrideCastPosition = false, SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
            FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
      } },
    } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "neutralize_tower.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars" } },
}

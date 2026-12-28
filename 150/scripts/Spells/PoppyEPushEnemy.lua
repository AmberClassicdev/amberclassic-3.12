-- Poppy, Heroic Charge: the target she pushes. NOT RETAIL: written for Amberline (the 3.12 client ships the name and its two effects, no code). PoppyHeroicCharge.lua
-- (Patches) picks the point and says whether the ground stopped it; the effects, the statuses and the wall's damage are those of PoppyHeroicChargePart2, which it replaces.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Caster" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Caster", DestVar = "TeamID" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBSetVarInTable, Params = { DestVar = "Spot", SrcVar = "NewTargetPos", SrcVarTable = "InstanceVars" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Spot", Speed = 1400, Gravity = 0, MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE,
      MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING, IdealDistance = 0 } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "HeroicCharge_cas.troy", Flags = 0, EffectIDVar = "Trail",
      EffectIDVarTable = "InstanceVars", TargetObjectVar = "Target", FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Caster" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanCast } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanCast } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
}
BuffOnMoveSuccessBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Blocked", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Caster" } },
    { Function = BBGetTeamID, Params = { TargetVar = "Caster", DestVar = "TeamID" } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Owner" } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "HeroicCharge_tar2.troy", Flags = 0, EffectIDVar = "Hit",
        TargetObjectVar = "Owner", FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Caster", TargetVar = "Owner", Damage = 0, DamageVar = "DamageTwo", DamageVarTable = "InstanceVars",
        DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0.4, PhysicalDamageRatio = 1,
        IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBApplyStun, Params = { AttackerVar = "Caster", TargetVar = "Owner", Duration = 1.5 } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBIssueOrder, Params = { WhomToOrderVar = "Caster", TargetOfOrderVar = "Owner", Order = AI_ATTACKTO } },
    } },
  } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}

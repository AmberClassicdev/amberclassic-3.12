-- NOT RETAIL. The missile of Deathfire Grasp. Client text of 3.12: "[client text]" Riot's 3.12 replays: the
-- buff DeathfireGraspSpell, type 27, 4 seconds.
CastingBreaksStealth = true
DoesntBreakShields = false
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = false
TargetExecuteBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.15, DestVar = "Damage", MathOp = MO_MULTIPLY } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
      DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "DeathfireGraspSpell",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1, NumberOfStacks = 1, Duration = 4,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "obj_DeathfireGrasp_debuff.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Doom", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Doom", EffectIDVarTable = "InstanceVars" } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = MAGIC_DAMAGE, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.2, DestVar = "DamageAmount",
        MathOp = MO_MULTIPLY } },
  } },
}

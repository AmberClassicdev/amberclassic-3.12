-- NOT RETAIL. The missile of Blackfire Torch (Spells/ItemBlackfireTorch.lua): 20% of the maximum health in 6 parts, one a second, and 20%
-- more magic damage taken for the same 6 seconds. Reconstruction: the damage of the torch itself is raised too ("all subsequent magic
-- damage"), and one part a second. In no 3.12 replay; the effect on the target is
-- TT_BlackfireTorch (3.11, maps 8 and 10: 44 of 44).
CastingBreaksStealth = true
DoesntBreakShields = false
DoesntTriggerSpellCasts = true
IsDamagingSpell = true
NotSingleTargetSpell = false
TargetExecuteBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.03333333333333333, DestVar = "Part",
      DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ItemBlackfireTorchSpell",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1, NumberOfStacks = 1, Duration = 6,
      BuffVarsTable = "NextBuffVars", TickRate = 1, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "TT_BlackfireTorch.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Doom", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBRequireVar, Params = { RequiredVar = "Part", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Parts", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Doom", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Parts", Src1VarTable = "InstanceVars", Value2 = 5, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "LifeTime", Value2 = 5.5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
        { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner",
            Damage = 0, DamageVar = "Part", DamageVarTable = "InstanceVars", DamageType = MAGIC_DAMAGE,
            SourceDamageType = DAMAGESOURCE_PERIODIC, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0,
            IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      } },
    } },
  } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DamageType", Value2 = MAGIC_DAMAGE, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.2, DestVar = "DamageAmount",
        MathOp = MO_MULTIPLY } },
  } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastPart", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Parts", Src1VarTable = "InstanceVars", Value2 = 6, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Parts", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Parts",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner",
          Damage = 0, DamageVar = "Part", DamageVarTable = "InstanceVars", DamageType = MAGIC_DAMAGE,
          SourceDamageType = DAMAGESOURCE_PERIODIC, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0,
          IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    } },
  } },
}

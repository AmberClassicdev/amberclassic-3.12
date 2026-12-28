-- NOT RETAIL. Bilgewater Cutlass. Client text of 3.12: "[client text]" Riot's 3.12 replays: the buff, type 10, 2 seconds, and 90 seconds on the slot.
CastingBreaksStealth = true
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PopupMessage1 = "game_floatingtext_Slowed"
TargetExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "BilgewaterCutlass", Src = 90 } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "PirateCutlass_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 100,
      DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0,
      IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.25 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "BilgewaterCutlass",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 2,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "Global_Slow.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "SlowFx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "SlowFx", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0,
      DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
}

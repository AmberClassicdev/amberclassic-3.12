-- NOT RETAIL. Blade of the Ruined King. Client text of 3.12: "[client text]" Riot's
-- 3.12 replays: the buff type 10 on the target and type 14 on the user, 3 seconds each; the heal comes with the missile
-- ItemSwordOfFeastAndFamineTransfuse. The heal is the health really taken (wiki, October 2013: "heals for the same amount"; Reconstruction:
-- after armor).
CastingBreaksStealth = true
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
PopupMessage1 = "game_floatingtext_Slowed"
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "Global_Slow.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "SlowFx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "SlowFx", EffectIDVarTable = "InstanceVars" } },
}
TargetExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemSwordOfFeastAndFamine", Src = 90 } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "PirateCutlass_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.15, DestVar = "Damage", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Value = 100, DestVar = "Damage", MathOp = MO_MAX } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Before", OwnerVar = "Target", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
      DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "After", OwnerVar = "Target", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Before", Src1Value = 0, Src2Var = "After", Src2Value = 0, DestVar = "FeastHeal",
      DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "FeastHeal", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 0, DestVar = "FeastHeal",
      DestVarTable = "CharVars", MathOp = MO_MAX } },
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Target", DestVar = "TargetSpeed" } },
  { Function = BBMath, Params = { Src1Var = "TargetSpeed", Src1Value = 0, Src2Value = 0.3, DestVar = "Stolen",
      DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ItemSwordOfFeastAndFamine",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 3,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
  { Function = BBSetSpell, Params = { SlotNumber = 7, SlotType = ExtraSlots, SlotBook = SPELLBOOK_CHAMPION,
      SpellName = "ItemSwordOfFeastAndFamineTransfuse", TargetVar = "Owner" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
      OverrideCastPosition = true, OverrideCastPosVar = "TargetPos", SlotNumber = 7, SlotType = ExtraSlots, OverrideForceLevel = 1,
      OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
      UpdateAutoAttackTimer = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemSwordOfFeastAndFamineSelf",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1, Duration = 3,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = -0.3 } },
}

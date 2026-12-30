-- Trundle, Subjugate (R). NOT RETAIL: rewritten by hand after the 1.0.0.132 script (Agony), whose numbers and shape the 3.12 rework replaced.
-- Patch notes V3.6 and the 3.12 tooltip: 20/24/28% (+2% per 100 ability power) of the target's maximum health as magic damage, half at once and
-- half in four parts, one a second (TrundlePainShred: the armor and magic resist). The notes say 20/22/24%, the 3.12 client 20/24/28 (Effect1).
-- Riot's 3.11 server, 14 casts in one game (3.12 has the same files): the first half with TrundlePainShred and TrundlePainHealBig, a missile that
-- flies from the target to Trundle; then, 1, 2, 3 and 4 seconds later, an eighth of the total with TrundlePainHeal. Each missile gives him the
-- damage before the target's magic resist (171 health for 142.8 in Frozen Domain, 196, 206.4 and 51.6 outside). TrundlePain is on the target for
-- 5 seconds. trundle_r_voice0 on no unit and at no place (14 of 14).
TargetExecuteBuildingBlocks = {
  { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "TrundlePain", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Damage, MaxStack = 1, NumberOfStacks = 1, Duration = 5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "TrundlePainShred", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1, NumberOfStacks = 1, Duration = 8, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 1, SpellName = "TrundlePain", LevelVar = "Level" } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Attacker", DestVar = "AP" } },
  { Function = BBMath, Params = { Src1Var = "AP", Src1Value = 0, Src2Value = 0.02, DestVar = "Bonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Percent", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 100, DestVar = "Percent", MathOp = MO_DIVIDE } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Total", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Total", Src1Value = 0, Src2Value = 2, DestVar = "FirstHalf", DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Total", Src1Value = 0, Src2Value = 8, DestVar = "TickDamage", DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
  { Function = BBSetVarInTable, Params = { DestVar = "TicksLeft", DestVarTable = "InstanceVars", SrcValue = 4 } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner", Damage = 0, DamageVar = "FirstHalf", DamageVarTable = "InstanceVars", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "SubjugateBig", DestVarTable = "CharVars", SrcVar = "FirstHalf", SrcVarTable = "InstanceVars" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "OwnerPos" } },
  { Function = BBSpellCast, Params = { CasterVar = "Attacker", TargetVar = "Attacker", PosVar = "Attacker", EndPosVar = "Attacker", OverrideCastPosition = true, OverrideCastPosVar = "OwnerPos",
      SlotNumber = 2, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", EffectName = "trundle_r_voice0.troy", AtOrigin312 = true, Flags = 0, EffectIDVar = "Voice", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTimeExecuted", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "TicksLeft", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "TicksLeft", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Value = 1, DestVar = "TicksLeft", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner", Damage = 0, DamageVar = "TickDamage", DamageVarTable = "InstanceVars", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLPERSIST, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      { Function = BBSetVarInTable, Params = { DestVar = "SubjugateTick", DestVarTable = "CharVars", SrcVar = "TickDamage", SrcVarTable = "InstanceVars" } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "OwnerPos" } },
      { Function = BBSpellCast, Params = { CasterVar = "Attacker", TargetVar = "Attacker", PosVar = "Attacker", EndPosVar = "Attacker", OverrideCastPosition = true, OverrideCastPosVar = "OwnerPos",
          SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
    } },
  } },
}

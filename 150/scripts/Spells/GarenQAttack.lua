-- NOT RETAIL: written for Amberline (150/scripts/README.md). Decisive Strike's attack: Effect1 of GarenQ + Coefficient (1.4) x total attack
-- damage, physical, once; then GarenQ ends (Riot: with the hit, 0.39 to 0.42 s after the cast). It can strike critically (1.0.0.145 notes);
-- that the whole hit is multiplied then is not proven. The unit is silenced for Effect3 s, structures are not.
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenQ", ResetDuration = 0 } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "GarenQ", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "GarenQ" } },
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Attacker", DestVar = "CritChance" } },
  { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Normal } },
  { Function = BBIf, Params = { Src1Var = "CritChance", CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Critical } },
  } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Silence", Effect = 3, SpellName = "GarenQ", LevelVar = "Level" } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
      DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1,
      SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBApplySilence, Params = { AttackerVar = "Attacker", TargetVar = "Target", Duration = 0, DurationVar = "Silence" } },
    } },
  } },
}

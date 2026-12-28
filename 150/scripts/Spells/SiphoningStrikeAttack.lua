-- Nasus: Siphoning Strike's charged attack (ExtraSpell1). NOT RETAIL: written for Amberline; the client file holds no code.
-- One basic attack that can critically strike, as the plain attack did before the override (HitResult the way the shipped VolibearQAttack
-- sets it). The strike's own damage is SiphoningStrikeNew's hit hook.
TargetExecuteBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Attacker", DestVar = "CritChance" } },
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "Damage" } },
  { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Normal } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "CritChance", CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Critical } },
      } },
    } },
  } },
  { Function = BBApplyDamage, Params = { TargetVar = "Target", AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", Damage = 0, DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}

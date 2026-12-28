-- NOT RETAIL: written by hand (the client ships this script without code). Consume: a lizard, Dragon or Baron adds 1% of Nunu's maximum health as magic damage to his attacks and spells (V3.7).
-- Reconstruction: once per hit, damage over time and other added damage left out.
BuffOnDealDamageBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Bites", SrcValue = false } },
  { Function = BBIf, Params = { Value1 = DAMAGESOURCE_ATTACK, CompareOp = CO_DAMAGE_SOURCETYPE_IS }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Bites", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Value1 = DAMAGESOURCE_SPELL, CompareOp = CO_DAMAGE_SOURCETYPE_IS }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Bites", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Value1 = DAMAGESOURCE_SPELLAOE, CompareOp = CO_DAMAGE_SOURCETYPE_IS }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Bites", SrcValue = true } },
  } },
  { Function = BBIf, Params = { Src1Var = "Bites", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
        { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.01, DestVar = "Bite", MathOp = MO_MULTIPLY } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0, DamageVar = "Bite", DamageType = MAGIC_DAMAGE,
            SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      } },
    } },
  } },
}

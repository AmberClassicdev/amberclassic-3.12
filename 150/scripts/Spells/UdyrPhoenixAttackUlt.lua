-- UdyrPhoenixAttack. Spirit Guard Udyr (skin 3) at rank 5 of the stance: the same attack under this name (102 in the 3.11 replays).
-- NOT RETAIL: the 3.12 client ships this script empty.
-- The attack that breathes fire is the other one (UdyrPhoenixStance.lua), so this one only counts.
TargetExecuteBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "BaseDamage" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "BaseDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Count", Src1Value = 0, Src1VarTable = "CharVars", Src2Value = 1, DestVar = "Count", DestVarTable = "CharVars", MathOp = MO_ADD } },
    { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "UdyrPhoenixStance", Counter = 0, CounterVar = "Count", CounterVarTable = "CharVars" } },
  } },
}

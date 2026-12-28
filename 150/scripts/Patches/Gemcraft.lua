-- NOT RETAIL. Gemcraft, Taric's passive (1.0.0.132 script: 7.5% of the damage of his attacks back as mana). Patch notes V3.03 and the 3.12 tooltip:
-- his basic attacks deal 2% of his maximum mana as bonus magic damage, twice that to champions. 3.12 replays: a hit of its own just before
-- the attack's (tooltip values 6.22 and 2 at 311 mana), none on turrets.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", New = true, Value = {
    { Function = BBSetBuffToolTipVar, Params = { Value = 2, Index = 2 } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTooltip", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
      { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.02, DestVar = "GemDamage", MathOp = MO_MULTIPLY } },
      { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "GemDamage", Index = 1 } },
    } },
  } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBMath", Where = { DestVar = "DamagePercent" }, Count = 1, Blocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "MaxMana", OwnerVar = "Owner", Function = GetMaxPAR, PARType = PAR_MANA } },
    { Function = BBMath, Params = { Src1Var = "MaxMana", Src1Value = 0, Src2Value = 0.02, DestVar = "GemDamage", MathOp = MO_MULTIPLY } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "GemDamage", Src1Value = 0, Src2Value = 2, DestVar = "GemDamage", MathOp = MO_MULTIPLY } },
    } },
  } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBIncPAR", Count = 1, Blocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0, DamageVar = "GemDamage", DamageType = MAGIC_DAMAGE,
        SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
    } },
  } },
}

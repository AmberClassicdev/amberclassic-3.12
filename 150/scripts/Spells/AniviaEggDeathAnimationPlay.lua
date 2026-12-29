-- The shell Blackfrost Anivia leaves as she hatches (Patches/Rebirth.lua) dies on the step after it appeared. NOT RETAIL: written for Amberline
-- (150/scripts/README.md); the 3.12 stub of Rebirth preloads a spell of this name.
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBApplyDamage, Params = { TargetVar = "Owner", AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", Damage = 10000, DamageType = TRUE_DAMAGE,
      SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
      IgnoreDamageCrit = false } },
}

-- NOT RETAIL. ItemHurricaneAttack, a bolt of Runaan's Hurricane (3.12 client text: 10 + half the attack damage, physical, with on-hit
-- effects). It does not strike critically, and what only the next attack carries (Spellblade, Static Charges, Cleave) stays with the attack
-- itself (wiki, 2013).
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = false
IsDamagingSpell = true
TargetExecuteBuildingBlocks = {
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Value = 0.5, DestVar = "Bolt", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Bolt", Src1Value = 0, Src2Value = 10, DestVar = "Bolt", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "BoltHit", DestVarTable = "CharVars", SrcValue = true } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "Bolt", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "BoltHit", DestVarTable = "CharVars", SrcValue = false } },
}

-- Spirit Guard Udyr (skin 3), Turtle Stance at rank 5: his attack takes this name in the same slot, 18 attacks in a replay of 3.11 (37f85301).
-- NOT RETAIL: the 3.12 client ships this script empty. Same hit as the plain attack of the stance (its patched 1.0.0.132 script);
-- the life steal is the stance's (UdyrTurtleStance).
TargetExecuteBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "BaseDamage" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "BaseDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}

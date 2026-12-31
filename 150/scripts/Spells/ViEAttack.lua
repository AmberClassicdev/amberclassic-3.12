-- NOT RETAIL: written for Amberline (150/scripts/README.md). Excessive Force's attack. The hit deals Effect1 of ViE + 1.15 x attack damage
-- + Coefficient x ability power in all, instead of the attack's damage (wiki; the @f3@ of Riot's tooltip is 1.15 x attack damage at every
-- rank, in all six games: the record's Effect2, 110 to 130, is not used); a critical strike raises it. The units within 200 of the target
-- and those in ViEArea's cone behind it (from the target, 35 degrees each side, 600 long; 3.11 to 3.13 replays) take the same without the
-- critical strike and without a stack of Denting Blows (RiotZed, 4.17 replays).
-- ViEFx only shows the wave behind the target. The work is in ViE.
TargetExecuteBuildingBlocks = {
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBApplyDamage, Params = { TargetVar = "Target", AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", Damage = 0,
      DamageVar = "TotalAD", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1,
      SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}

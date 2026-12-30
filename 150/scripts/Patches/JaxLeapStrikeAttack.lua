-- NOT RETAIL. JaxLeapStrikeAttack (1.0.0.132 script: the blow of Jax's Leap Strike, which also deals a readied Empower). The script keeps Empower's
-- 1.0.0.132 damage (40 / 85 / 130 / 175 / 220); in 3.12 it is Effect1 of JaxEmpowerTwo (40 / 75 / 110 / 145 / 180), as for the empowered attack.
-- Replays of 3.11 and 3.12: 82 Leap Strikes with Empower deal the new numbers; with the old ones ours was 130/110, 175/145 or 220/180 of the blow from rank 3.
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Where = { DamageType = MAGIC_DAMAGE }, Count = 1,
    Set = { DamageByLevel = { 40, 75, 110, 145, 180 } } },
}

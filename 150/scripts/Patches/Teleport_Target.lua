-- NOT RETAIL. Teleport_Target (1.0.0.132 script: the minion or ward a Teleport goes to) with the 3.12 effect names: the release preloads
--   teleport_target_green and teleport_target_red. 3.12 replays: green for an ally of the caster, red for an enemy, on no bind, aimed at the unit.
-- the 3.12 file of the script sets PersistsThroughDeath.
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "Teleport_target.troy" }, Set = { EffectName = "teleport_target_green.troy", EffectNameForOtherTeam = "teleport_target_red.troy" } },
}

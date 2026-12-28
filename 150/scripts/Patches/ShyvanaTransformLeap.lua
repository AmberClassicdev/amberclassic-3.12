-- NOT RETAIL. ShyvanaTransformLeap (1.0.0.132 script, which still runs on 1.0.0.150): the leap has no target unit, and Riot sent this effect with
-- target 0 (53 of 53 in the replays); here Target read as Shyvana.
-- The type of ShyvanaTransformDamage in the 3.12 replays is Knockback (3 adds measured).
-- The push lasts 0.25 seconds (3.12 replays, 3 of 3).
Patches = {
  { Global = "BuffOnMoveSuccessBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "shyvana_ult_impact_01.troy" }, Set = { TargetObjectVar = "Nothing" } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaTransformDamage", BuffType = BUFF_Stun }, Count = 1, Set = { BuffType = BUFF_Knockback } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ShyvanaTransformDamage" }, Count = 1, Set = { Duration = 0.25 } },
}

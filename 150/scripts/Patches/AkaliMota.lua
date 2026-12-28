-- NOT RETAIL. AkaliMota, Mark of the Assassin (Q) (1.0.0.132 script) with the 3.12 tooltip: the throw deals Effect5 (+ Coefficient), the mark Effect1
-- (+ Coefficient2, 0.5).
-- the 3.12 file of the script sets PersistsThroughDeath.
Patches = {
  { Global = "PersistsThroughDeath", Value = true, New = true },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Where = { DamageVar = "MotaDamage" }, Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "Throw312", Effect = 5, SpellName = "AkaliMota" } } },
    Remove = { "DamageVarTable" }, Set = { DamageVar = "Throw312" } },
  { Global = "BuffOnBeingHitBuildingBlocks", Function = "BBApplyDamage", Where = { DamageVar = "MotaDamage" }, Count = 1,
    Set = { SpellDamageRatio = 0.5 } },
}

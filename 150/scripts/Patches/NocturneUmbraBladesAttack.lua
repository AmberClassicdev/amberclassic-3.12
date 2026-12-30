-- NOT RETAIL. NocturneUmbraBladesAttack (1.0.0.132 script) with the effect of 3.12: on the units around the one attacked it stands on the chest; the
-- attacked unit's has no bone (3.12 replays, 24 attacks).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "NocturneUmbraBlades_tar.troy", BindObjectVar = "Unit" }, Count = 3,
    Set = { BoneName = "C_BUFFBONE_GLB_CHEST_LOC" } },
}

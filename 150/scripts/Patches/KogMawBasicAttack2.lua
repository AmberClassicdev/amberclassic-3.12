-- NOT RETAIL. KogMawBasicAttack2 (1.0.0.132 script) with the effect of 3.12: the splash of a plain attack stands on the chest and names Kog'Maw as its
-- caster (899 of 899 in the 3.11 and 3.12 replays); the one of Bio-Arcane Barrage stays as the script has it (287 of 287).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "KogMawSpatter.troy" },
    Set = { BoneName = "C_BUFFBONE_GLB_CHEST_LOC", SendsCaster = true } },
}

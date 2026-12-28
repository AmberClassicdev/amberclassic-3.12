-- NOT RETAIL. CassiopeiaTwinFang, Twin Fang (E) (1.0.0.132 script) with the V3.7 change: "Now counts as a single target spell for the sake of items like
-- Rylai's Crystal Scepter".
-- The ability power ratio is Effect4 of the 3.12 spell data: 0.55, 0.45 on the Twisted Treeline (MapValues312.cs).
Patches = {
  { Global = "TargetExecuteBuildingBlocks", Function = "BBApplyDamage", Where = { SourceDamageType = "DAMAGESOURCE_SPELLPERSIST" }, Count = 1,
    Before = { { Function = BBGetSpellEffect, Params = { DestVar = "Ratio312", Effect = 4 } } },
    Set = { SourceDamageType = DAMAGESOURCE_SPELL, SpellDamageRatio = 0, SpellDamageRatioVar = "Ratio312" } },
}

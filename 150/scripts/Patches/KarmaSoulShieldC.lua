-- NOT RETAIL. The Karma of before V3.5, added beside the 3.12 one (OldKarma). KarmaSoulShieldC is the 1.0.0.132 script; four of its effects have a
-- namesake with other contents in the 3.12 client (they belong to the reworked Karma), so the added champion's own files have the prefix "old".
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "karma_soulShield_buf.troy" },
    Set = { EffectName = "oldkarma_soulShield_buf.troy" } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "KarmaSoulShieldSound.troy" },
    Set = { EffectName = "oldKarmaSoulShieldSound.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "karma_soulShield_buf_mantra.troy" },
    Set = { EffectName = "oldkarma_soulShield_buf_mantra.troy" } },
  { Global = "TargetExecuteBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "karma_souldShiled_ult_unit_tar.troy" },
    Set = { EffectName = "oldkarma_souldShiled_ult_unit_tar.troy" } },
}

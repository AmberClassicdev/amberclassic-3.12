-- NOT RETAIL: written for Amberline (150/scripts/README.md). Perseverance inactive: a 9 s timer GarenPassive starts and renews. That its
-- icon shows is taken from its 3.12 tooltip and picture (no 3.12 replay has Garen).
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "GarenPassiveHeal", ResetDuration = 0 } },
}

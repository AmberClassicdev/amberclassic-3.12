-- NOT RETAIL: written by hand (the client ships this script without code). Chomp's slow (patch notes V3.6: 75% for 0.1 seconds, added by TrundleQ).
OnBuffActivateBuildingBlocks = {
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = -0.75 } },
}

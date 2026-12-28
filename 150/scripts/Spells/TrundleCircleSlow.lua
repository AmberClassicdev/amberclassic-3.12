-- NOT RETAIL: written by hand (the client ships this script without code). The slow around the Pillar of Ice; TrundleCircle gives MoveSpeedMod.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
}

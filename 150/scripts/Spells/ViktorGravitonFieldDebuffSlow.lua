-- NOT RETAIL: written by hand (the client ships this script without code). Gravity Field's slow, apart from the charges of its stun (ViktorGravitonFieldDebuff); ViktorGravitonField gives MovementSpeedMod.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MovementSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, TargetVar = "Owner", SourceVar = "Attacker" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", DeltaVar = "MovementSpeedMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
}

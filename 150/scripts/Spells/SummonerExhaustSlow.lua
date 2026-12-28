-- NOT RETAIL. SummonerExhaustSlow, the slow of Exhaust under its 3.12 name; the blocks are those of ExhaustSlow in 1.0.0.132.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBApplyAssistMarker, Params = { Duration = 10, SourceVar = "Attacker", TargetVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
}

-- NOT RETAIL. SummonerReviveMarker, the bonus Health of Revive with Summoner's Insight, under its 3.12 name; the blocks are those of
--   ReviveMarker in 1.0.0.132.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "HealthMod", RequiredVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", DeltaVar = "HealthMod", DeltaVarTable = "InstanceVars", Delta = 0 } },
}

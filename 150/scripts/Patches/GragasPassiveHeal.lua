-- NOT RETAIL. GragasPassiveHeal (1.0.0.132 script), Happy Hour. 3.11 to 3.13 replays: regeneration in his statistics, 0.5 % of the maximum health a
-- second for the 4 seconds of the buff (559 of 618 adds; 2 % in all as before), not two heals of 1 %.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBMath", Where = { DestVar = "HealAmount" }, Count = 1, Set = { Src2Value = 0.005 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBExecutePeriodically", Count = 1, Blocks = {} },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIncStat, Params = { Stat = IncFlatHPRegenMod, TargetVar = "Owner", Delta = 0, DeltaVar = "HealAmount", DeltaVarTable = "InstanceVars" } },
  } },
}

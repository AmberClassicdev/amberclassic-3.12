-- NOT RETAIL: written by hand (the client ships this script without code). Ashe has 100 Focus: her next attack is a critical strike (3.12 tooltip).
-- 3.12 replays: her critical strike chance is 1 while this buff is on. CharScriptAshe adds it and takes it away.
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatCritChanceMod, TargetVar = "Owner", Delta = 1 } },
}

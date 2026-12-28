-- NOT RETAIL: written for Amberline (150/scripts/README.md). Gathering Fire, the icon she always has: @f1@ 2 s for an ability, @f2@ 1 s for
-- a basic attack (Riot).
PersistsThroughDeath = true
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastTip", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBSetBuffToolTipVar, Params = { Value = 2, Index = 1 } },
    { Function = BBSetBuffToolTipVar, Params = { Value = 1, Index = 2 } },
  } },
}

-- NOT RETAIL. Patch notes V3.9: the matter lands after 1.25 seconds.
-- The replays of 3.11 and 3.12 show it to the step (1.49 to 1.54 s after the cast answer, 0.25 s of it the cast), so a timer ends the marker's buff;
-- TickRate 0.03 makes it run every step.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 1.2 }, Count = 1, Set = { Duration = 1.5, TickRate = 0.03 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1.25, TrackTimeVar = "Land312", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}

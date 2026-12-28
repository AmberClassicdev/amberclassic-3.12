-- NOT RETAIL. SpiritFire, Nasus's Spirit Fire (1.0.0.132 script): the fire takes 0.25 s to land after its warning, to the step (0.26 to 0.30 s in the
-- replays of 3.11 and 3.12, 213 casts). A buff that runs out ends on its holder's next pass, up to 0.25 s later, so a timer ends this one;
-- TickRate 0.03 makes it run every step.
Patches = {
  { Global = "SelfExecuteBuildingBlocks", Function = "BBSpellBuffAdd", Where = { Duration = 0.25 }, Count = 1, Set = { Duration = 0.5, TickRate = 0.03 } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "Land312", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}

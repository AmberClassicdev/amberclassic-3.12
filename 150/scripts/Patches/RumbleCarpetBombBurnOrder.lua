-- NOT RETAIL. RumbleCarpetBombBurnOrder, The Equalizer (R) (1.0.0.132 script) with the V3.5 change: "the area burn damage now starts immediately instead of after a 0.5 second
-- delay". The amounts are rows of BbScriptOverrides.Line312.cs.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBExecutePeriodically", Where = { TimeBetweenExecutions = 0.5 }, Count = 1,
    Set = { ExecuteImmediately = true } },
}

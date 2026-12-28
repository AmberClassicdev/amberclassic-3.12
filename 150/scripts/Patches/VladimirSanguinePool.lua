-- NOT RETAIL. VladimirSanguinePool (1.0.0.132 script) with the 1.0.0.143 change "Sanguine Pool: movement speed bonus now decays over time" (Vladimir's
-- patch history on the League of Legends wiki, V1.0.0.143). The 132 script holds +37.5% for one second and drops it at once. Riot's 1.0.0.151 replay
-- 77d78e84 (44 pools; Vladimir is unchanged in 151) replicates the bonus halved on every pass of its holder: 37.5%, 18.75%, 9.375%, 4.6875%, then
-- none one second in.
-- 3.12: the pool heals for 12.5% of the damage (3.12 tooltip); the 132 script writes 15%.
-- 3.12: the slow is the pool's own buff, VladimirSanguinePoolSlow, one per unit, for 0.3 s and renewed every 0.25 s, so it ends as the unit leaves
-- (3.11 replays, every add; the 3.12 client has the same buff). The 132 script gives Slow for one second.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "Slow" }, Count = 1,
    Set = { BuffName = "VladimirSanguinePoolSlow", BuffAddType = BUFF_REPLACE_EXISTING, MaxStack = 1, Duration = 0.3 } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBExecutePeriodically", Where = { TrackTimeVar = "LastTimeExecuted2" }, Count = 1, Before = {
      { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "HasteDecay150", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false },
        SubBlocks = {
          { Function = BBMath, Params = { Src1Var = "HasteBoost", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.5, DestVar = "HasteBoost", DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
        } },
    } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBMath", Where = { DestVar = "HealAmount" }, Count = 1,
    Set = { Src1Value = 0.125 } },
}

-- NOT RETAIL. ShatterAura (1.0.0.132 script: 10 to 30 armor by rank). Patch notes V3.03 and V3.04, 3.12 tooltip (Effect4): nearby allied champions gain
-- 12% of Taric's armor. 3.12 replay: Taric has it too, it is taken again every second and counts the armor it gave him the second before
-- (40.56 armor, then 55.43, 57.21, 57.43 and 57.45 with the 10 of his own bonus).
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBSetVarInTable", Where = { DestVar = "ArmorBonus" }, Count = 1, Blocks = {} },
  { Global = "BuffOnUpdateActionsBuildingBlocks", New = true, Value = {
    { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastArmorTime", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetArmor, TargetVar = "Attacker", DestVar = "TaricArmor" } },
      { Function = BBMath, Params = { Src1Var = "TaricArmor", Src1Value = 0, Src2Value = 0.12, DestVar = "ArmorBonus", DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
    } },
  } },
  { Global = "OnBuffActivateBuildingBlocks", New = true, Value = {
    { Function = BBSetVarInTable, Params = { DestVar = "ArmorBonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
  } },
}

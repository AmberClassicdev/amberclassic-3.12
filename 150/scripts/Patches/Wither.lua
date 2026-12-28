-- NOT RETAIL. Wither (W) (1.0.0.132 script) with the V3.6 change: "Attack speed slow amount has been halved".
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = "IncPercentMultiplicativeAttackSpeedMod" }, Count = 1,
    Before = {
      { Function = BBMath, Params = { Src1Var = "SpeedMod", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.5, DestVar = "AttackSlow312", MathOp = MO_MULTIPLY } },
    },
    Remove = { "DeltaVarTable" }, Set = { DeltaVar = "AttackSlow312" } },
}

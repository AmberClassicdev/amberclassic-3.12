-- NOT RETAIL: written for Amberline (150/scripts/README.md). Berserker Rage: 1 percent attack speed for each percent of health Olaf misses
-- (tooltip).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "Now", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Part",
      MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Part", Src2Value = 0, DestVar = "Missing", MathOp = MO_SUBTRACT } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Missing" } },
}

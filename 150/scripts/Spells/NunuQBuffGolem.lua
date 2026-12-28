-- NOT RETAIL: written by hand (the client ships this script without code). Consume: a golem gives 10% size and 10% maximum health, healed when gained (V3.7).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.1, DestVar = "BonusHealth", DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", DeltaVar = "BonusHealth", DeltaVarTable = "InstanceVars", Delta = 0 } },
  { Function = BBIncHealth, Params = { TargetVar = "Owner", Delta = 0, DeltaVar = "BonusHealth", DeltaVarTable = "InstanceVars", HealerVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatHPPoolMod, TargetVar = "Owner", DeltaVar = "BonusHealth", DeltaVarTable = "InstanceVars", Delta = 0 } },
  { Function = BBIncScaleSkinCoef, Params = { OwnerVar = "Owner", Scale = 0.1 } },
}

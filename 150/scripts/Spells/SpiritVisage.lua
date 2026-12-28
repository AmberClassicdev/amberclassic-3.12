-- NOT RETAIL. SpiritVisage, the passive of Spirit Visage (3.12 client text: self-healing, health regeneration, life steal and spell vamp
-- raised by 20%). Shape of the 1.0.0.132 script.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "LifeSteal", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "SpellVamp", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetPercentLifeStealMod, TargetVar = "Owner", DestVar = "LifeSteal" } },
  { Function = BBMath, Params = { Src1Var = "LifeSteal", Src1Value = 0, Src2Var = "LifeSteal", Src2VarTable = "InstanceVars",
      Src2Value = 0, DestVar = "LifeSteal", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "LifeSteal", Src1Value = 0, Src2Value = 0.2, DestVar = "LifeSteal",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBGetStat, Params = { Stat = GetPercentSpellVampMod, TargetVar = "Owner", DestVar = "SpellVamp" } },
  { Function = BBMath, Params = { Src1Var = "SpellVamp", Src1Value = 0, Src2Var = "SpellVamp", Src2VarTable = "InstanceVars",
      Src2Value = 0, DestVar = "SpellVamp", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "SpellVamp", Src1Value = 0, Src2Value = 0.2, DestVar = "SpellVamp",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentHPRegenMod, TargetVar = "Owner", Delta = 0.2 } },
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", Delta = 0, DeltaVar = "LifeSteal",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentSpellVampMod, TargetVar = "Owner", Delta = 0, DeltaVar = "SpellVamp",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnHealBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Health", Value2 = 0, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Target", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 1.2, DestVar = "EffectiveHeal", MathOp = MO_MULTIPLY } },
      { Function = BBSetReturnValue, Params = { SrcVar = "EffectiveHeal" } },
    } },
  } },
}

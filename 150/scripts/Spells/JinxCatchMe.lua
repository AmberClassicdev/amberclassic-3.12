-- NOT RETAIL: written for Amberline (150/scripts/README.md). Catch me if you can!: Jinx carries it from the start of a game against Vi or
-- Caitlyn (Riot, two 3.12 games). The tooltip counts the deaths of either she had a part in (Riot: 1 after Caitlyn's death by an ally of
-- Jinx, nothing for the deaths she had no part in).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Cops", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnKillBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Who" } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Caitlyn", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Cops", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Cops",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Cops", ValueVarTable = "InstanceVars" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Vi", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Cops", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Cops",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Cops", ValueVarTable = "InstanceVars" } },
    } },
  } },
}
BuffOnAssistBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Who" } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Caitlyn", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Cops", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Cops",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Cops", ValueVarTable = "InstanceVars" } },
    } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Vi", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Cops", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Cops",
          DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Cops", ValueVarTable = "InstanceVars" } },
    } },
  } },
}

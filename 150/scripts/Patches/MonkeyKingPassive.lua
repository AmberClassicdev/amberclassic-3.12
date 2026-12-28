-- NOT RETAIL. MonkeyKingPassive (1.0.0.132 script: Wukong's Stone Skin, 4, 6 or 8 armor and magic resist for each enemy champion in sight).
-- On the Crystal Scar (V3.11) and the Twisted Treeline (V3.12): "Armor and magic resist per rank reduced to 2 / 4 / 6 from 4 / 6 / 8". The client
-- has no value for it, only the tooltip's @f1@. The script writes the tooltip right after the defense of each level step, so the step is cut there.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetBuffToolTipVar", Where = { Value = 4 }, Set = { Value = 0, ValueVar = "PerEnemy312" }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "PerEnemy312", SrcValue = 4 } },
    { Function = BBGetMapID150, Params = { DestVar = "Map312" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Map312", Value2 = 8, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Map312", Value2 = 10, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Cut312", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "PerEnemy312", SrcValue = 2 } },
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 2, DestVar = "DefenseToAdd",
        DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 4, DestVar = "DefenseToAdd",
        DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
    } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetBuffToolTipVar", Where = { Value = 6 }, Set = { Value = 0, ValueVar = "PerEnemy312" }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "PerEnemy312", SrcValue = 6 } },
    { Function = BBGetMapID150, Params = { DestVar = "Map312" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Map312", Value2 = 8, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Map312", Value2 = 10, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Cut312", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "PerEnemy312", SrcValue = 4 } },
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 4, DestVar = "DefenseToAdd",
        DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 6, DestVar = "DefenseToAdd",
        DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
    } },
  } },
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBSetBuffToolTipVar", Where = { Value = 8 }, Set = { Value = 0, ValueVar = "PerEnemy312" }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "PerEnemy312", SrcValue = 8 } },
    { Function = BBGetMapID150, Params = { DestVar = "Map312" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = false } },
    { Function = BBIf, Params = { Src1Var = "Map312", Value2 = 8, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Map312", Value2 = 10, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Cut312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Cut312", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "PerEnemy312", SrcValue = 6 } },
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 6, DestVar = "DefenseToAdd",
        DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 8, DestVar = "DefenseToAdd",
        DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
    } },
  } },
}

-- NOT RETAIL. ShyvanaDragonScales (1.0.0.132 script: 10/15/20 armor and magic resist by rank of the ultimate). Patch notes V3.9: the passive Dragonborn gives
-- 5/10/15/20 at levels 1/6/11/16, twice that in dragon form. 3.12 replay: +5 on both at level 6, +10 on entering dragon form, -10 on leaving it.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBIfHasBuff", Count = 1, Blocks = {
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBElse", Count = 1, Blocks = {
    } },
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBGetSlotSpellInfo", Count = 1, Blocks = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "DefenseToAdd", DestVarTable = "InstanceVars", SrcValueByLevel = { 5, 5, 5, 5, 5, 10, 10, 10, 10, 10, 15, 15, 15, 15, 15, 20, 20, 20, 20 } } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ShyvanaTransform" }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Value = 2, DestVar = "DefenseToAdd", DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
    } },
  } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { Stat = IncFlatArmorMod }, Count = 1, Before = {
    { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
    { Function = BBSetVarInTable, Params = { DestVar = "DefenseToAdd", DestVarTable = "InstanceVars", SrcValueByLevel = { 5, 5, 5, 5, 5, 10, 10, 10, 10, 10, 15, 15, 15, 15, 15, 20, 20, 20, 20 } } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ShyvanaTransform" }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "DefenseToAdd", Src1Value = 0, Src1VarTable = "InstanceVars", Src2Value = 2, DestVar = "DefenseToAdd", DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
    } },
  } },
}

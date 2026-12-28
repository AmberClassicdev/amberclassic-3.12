-- NOT RETAIL: written for Amberline (150/scripts/README.md). Jinx's taunt against Vi, while she is seen within 1250 (Riot, 3.12: 35 times).
-- The client's stub has the name.
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Near", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = 0 } },
  { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1180,
      Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 5, InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Who" } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Vi", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = 1 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Seen", Src2Var = "Near", Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Near", DestVarTable = "InstanceVars", SrcVar = "Seen" } },
    { Function = BBIf, Params = { Src1Var = "Seen", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "Taunt_Vi", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JinxQ" }, SubBlocks = {
        { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "R_Taunt", OwnerVar = "Owner" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
      } },
    } },
  } },
}

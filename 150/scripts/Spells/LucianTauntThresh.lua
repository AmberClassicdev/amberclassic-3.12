-- NOT RETAIL: written for Amberline (150/scripts/README.md). Lucian's taunt against Thresh. The client's 3.12 stub and clip have the name;
-- the only game seen is a 3.15 one, whose distances agree with Jinx's and Vi's 1250. The stubs LucianTauntHecarim and
-- LucianTauntMordekaiser are not written: no replay shows them.
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Near", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = 0 } },
  { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1180,
      Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 5, InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Who" } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Thresh", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = 1 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Seen", Src2Var = "Near", Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Near", DestVarTable = "InstanceVars", SrcVar = "Seen" } },
    { Function = BBIf, Params = { Src1Var = "Seen", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "Taunt_Thresh", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
    } },
  } },
}

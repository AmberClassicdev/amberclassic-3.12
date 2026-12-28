-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vi's taunt against Caitlyn, while she is seen within 1250 (Riot: 34 times,
-- 1116 to 1239 from her as they walked up). The client's stub has the name. It also gives Vi and a Caitlyn of her team ViOnTheCase at the
-- start (Riot, a 3.12 game).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Near", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = 0 } },
  { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 1180,
      Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 5, InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Who" } },
    { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Caitlyn", CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = 1 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Seen", Src2Var = "Near", Src2VarTable = "InstanceVars", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Near", DestVarTable = "InstanceVars", SrcVar = "Seen" } },
    { Function = BBIf, Params = { Src1Var = "Seen", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OverrideAnim = "Taunt2", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Taunt", OwnerVar = "Owner" } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "ViCase", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "ViCase", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 50000,
        Flags = "AffectFriends AffectHeroes NotAffectSelf ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Who" } },
      { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Caitlyn", CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViOnTheCase",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViOnTheCase",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
            Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
  } },
}

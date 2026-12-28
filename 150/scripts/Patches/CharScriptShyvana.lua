-- NOT RETAIL. Patch notes V3.9: the ultimate gives 1/2/3 fury every 1.5 s by rank (1 before), and Dragonborn, the new passive, gives armor and magic resist
-- from the first level (ShyvanaDragonScales).
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBIncPAR", Where = { Delta = 1 }, Count = 1, Set = { DeltaVar = "FuryGain", Delta = 0 }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "FuryGain", SrcValueByLevel = { 1, 2, 3 } } },
  } },
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ShyvanaDragonScales", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}

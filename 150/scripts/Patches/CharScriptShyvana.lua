-- NOT RETAIL. Patch notes V3.9: the ultimate gives 1/2/3 fury every 1.5 s by rank (1 before), and Dragonborn, the new passive, gives armor and magic resist
-- from the first level (ShyvanaDragonScales). Patch notes V1.0.0.153: on the Crystal Scar (OdinPlayerBuff) an attack gives 25% more fury, 2.5 for 2.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBIncPAR", Where = { Delta = 1 }, Count = 1, Set = { DeltaVar = "FuryGain", Delta = 0 }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "FuryGain", SrcValueByLevel = { 1, 2, 3 } } },
  } },
  { Global = "CharOnActivateBuildingBlocks", Append = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ShyvanaDragonScales", BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
  { Global = "CharOnHitUnitBuildingBlocks", Function = "BBIncPAR", Where = { Delta = 2 }, Count = 1, Set = { DeltaVar = "AuraFury" }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "AuraFury", SrcValue = 0 } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "OdinPlayerBuff" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "AuraFury", SrcValue = 0.5 } },
    } },
  } },
}

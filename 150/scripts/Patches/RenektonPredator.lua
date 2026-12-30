-- NOT RETAIL. Reign of Anger (1.0.0.132 script), patch notes V1.0.0.153, Crystal Scar's aura: "Renekton receives 33% bonus Fury for attacks". The aura is
-- OdinPlayerBuff, on every champion of that map alone. Choice: the part he gains at low health grows by as much. Not seen in a replay.
Patches = {
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBIncPAR", Where = { Delta = 5 }, Count = 1, Set = { DeltaVar = "AuraFury" }, Before = {
    { Function = BBSetVarInTable, Params = { DestVar = "AuraFury", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "AuraLowHealthFury", SrcValue = 0 } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "OdinPlayerBuff" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "AuraFury", SrcValue = 1.65 } },
      { Function = BBSetVarInTable, Params = { DestVar = "AuraLowHealthFury", SrcValue = 0.825 } },
    } },
  } },
  { Global = "BuffOnHitUnitBuildingBlocks", Function = "BBIncPAR", Where = { Delta = 2.5 }, Count = 1, Set = { DeltaVar = "AuraLowHealthFury" } },
}

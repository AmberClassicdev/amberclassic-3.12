-- NOT RETAIL. Battle Fury (1.0.0.132 script), patch notes V1.0.0.153, Crystal Scar's aura: "Tryndamere receives 33% bonus Fury for attacks, critical
-- strikes, and kills". The aura is OdinPlayerBuff, on every champion of that map alone. Not seen in a replay (no game of that map has him).
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "OdinPlayerBuff" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "furyPerHit", DestVarTable = "InstanceVars", SrcValue = 6.65 } },
      { Function = BBSetVarInTable, Params = { DestVar = "furyPerCrit", DestVarTable = "InstanceVars", SrcValue = 13.3 } },
      { Function = BBSetVarInTable, Params = { DestVar = "furyPerKill", DestVarTable = "InstanceVars", SrcValue = 13.3 } },
    } },
  } },
}

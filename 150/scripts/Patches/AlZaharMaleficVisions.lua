-- NOT RETAIL. AlZaharMaleficVisions (1.0.0.132 script) for the V3.10 fix "Voidlings repeatedly switching targets when more than one is affected by Malefic
-- Visions": the renewal each 0.45 s leaves alone a voidling that another carrier of the spell has taunted, so they keep to the last one it reached.
Patches = {
  { Global = "BuffOnUpdateActionsBuildingBlocks", Function = "BBApplyTaunt", Count = 1, Blocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Free312", SrcValue = true } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Nothing", BuffName = "Taunt" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Free312", SrcValue = false } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "Taunt" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Free312", SrcValue = true } },
    } },
    { Function = BBIf, Params = { Src1Var = "Free312", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBApplyTaunt, Params = { AttackerVar = "Owner", TargetVar = "Unit", Duration = 1.5 } },
    } },
  } },
}

-- NOT RETAIL. Visionary (1.0.0.132 script) for the V3.6 change "No longer expends Visionary if the target dies before Consume resolves": Consume does not take
-- the buff as it is cast; Consume.lua takes it as it lands.
Patches = {
  { Global = "BuffOnSpellCastBuildingBlocks", Function = "BBSpellBuffRemoveCurrent", Count = 1, Blocks = {
    { Function = BBGetCastInfo, Params = { DestVar = "SpellName312", Info = GetSpellName } },
    { Function = BBIf, Params = { Src1Var = "SpellName312", Value2 = "consume", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}

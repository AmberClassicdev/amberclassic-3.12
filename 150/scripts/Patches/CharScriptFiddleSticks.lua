-- NOT RETAIL. CharScriptFiddlesticks (1.0.0.132 script). Patch notes V3.10: Dread no longer reduces Baron Nashor's, Dragon's or Vilemaw's magic
-- resist. The aura's mark, whose only effect is that reduction, is not put on them.
Patches = {
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Function = "BBSpellBuffAdd", Where = { BuffName = "ParanoiaMissChance" }, Count = 1, Blocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "SkinName" } },
    { Function = BBIf, Params = { Src1Var = "SkinName", Value2 = "Dragon", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "SkinName", Value2 = "Worm", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "SkinName", Value2 = "TT_Spiderboss", CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = "Matched" } } },
      } },
    } },
  } },
}

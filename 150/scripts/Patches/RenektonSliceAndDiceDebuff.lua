-- NOT RETAIL. RenektonSliceAndDiceDebuff (1.0.0.132 script). Patch notes V1.0.0.151: Slice and Dice's armor reduction no longer applies to Dragon.
-- The buff keeps its place; its armor change is left out on Dragon.
Patches = {
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBIncStat", Where = { DeltaVar = "ArmorShred" }, Count = 1, Blocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Owner", DestVar = "SkinName" } },
    { Function = BBIf, Params = { Src1Var = "SkinName", Value2 = "Dragon", CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
  { Global = "BuffOnUpdateStatsBuildingBlocks", Function = "BBIncStat", Where = { DeltaVar = "ArmorShred" }, Count = 1, Blocks = {
    { Function = BBGetUnitSkinName, Params = { TargetVar = "Owner", DestVar = "SkinName" } },
    { Function = BBIf, Params = { Src1Var = "SkinName", Value2 = "Dragon", CompareOp = CO_NOT_EQUAL }, SubBlocks = { { Function = "Matched" } } },
  } },
}

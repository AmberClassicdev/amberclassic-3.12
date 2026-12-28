-- NOT RETAIL, Reconstruction (3.12.0.258): the client ships HowlingAbyssTurretAnimDelay empty. It holds the Break clip of HowlingAbyssTurretSkinSwap;
-- its end shows the damaged model (skin 2 after Break1, 3 after Break2). A turret that dies meanwhile keeps the death's model.
NonDispellable = true
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "TurretStage", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPushCharacterData, Params = { TargetVar = "Owner", IDVar = "SkinLayer", IDVarTable = "InstanceVars", SkinNameVar = "TurretModel", SkinNameVarTable = "CharVars", SkinID = 2, OverrideSpells = false } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "TurretStage", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPushCharacterData, Params = { TargetVar = "Owner", IDVar = "SkinLayer", IDVarTable = "InstanceVars", SkinNameVar = "TurretModel", SkinNameVarTable = "CharVars", SkinID = 3, OverrideSpells = false } },
  } },
}

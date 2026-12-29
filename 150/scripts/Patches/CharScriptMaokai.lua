-- NOT RETAIL. Haunted Maokai (skin 4) climbs out of the ground at each resurrection: Respawn in place of his idle until his first step (7 of 7 in a
-- 3.11 replay; the clip is in no other skin's animation file).
Patches = {
  { Global = "CharOnResurrectBuildingBlocks", Append = {
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin312" } },
    { Function = BBIf, Params = { Src1Var = "Skin312", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Respawn", OwnerVar = "Owner" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Rising312", DestVarTable = "CharVars", SrcValue = 1 } },
    } },
  } },
  { Global = "UpdateSelfBuffActionsBuildingBlocks", Append = {
    { Function = BBIf, Params = { Src1Var = "Rising312", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBPredictUnitPosition, Params = { UnitVar = "Owner", Time = 0.1, PositionVar = "Ahead312", MovingVar = "Moving312" } },
      { Function = BBIf, Params = { Src1Var = "Moving312", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Rising312", DestVarTable = "CharVars", SrcValue = 0 } },
      } },
    } },
  } },
}

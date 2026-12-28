-- NOT RETAIL: written for Amberline (150/scripts/README.md). Zed's hidden marker. It picks the clip of his next attack: Attack_Passive when
-- Contempt for the Weak will trigger (Riot overrides Attack1, Attack2 and Crit).
BuffOnPreAttackBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Ready", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "ZedPassiveCD" }, SubBlocks = {
        { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Target", Function = GetHealth, PARType = PAR_MANA } },
        { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth, PARType = PAR_MANA } },
        { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
        { Function = BBIf, Params = { Src1Var = "Health", Src2Var = "Half", CompareOp = CO_LESS_THAN }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Ready", SrcValue = 1 } },
        } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Ready", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "Attack_Passive", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OverrideAnim = "Attack_Passive", OwnerVar = "Owner" } },
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Crit", OverrideAnim = "Attack_Passive", OwnerVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OwnerVar = "Owner" } },
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OwnerVar = "Owner" } },
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Crit", OwnerVar = "Owner" } },
  } },
}

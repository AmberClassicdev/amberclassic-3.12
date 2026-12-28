-- NOT RETAIL: written for Amberline (150/scripts/README.md). Wuju Style is active: each attack that lands deals Effect3 + Effect2 percent
-- of his attack damage more, as true damage, not to structures (tooltip, wiki).
OnBuffActivateBuildingBlocks = {
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE", OverrideAnim = "_WUJUSUPERCHARGED", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE2", OverrideAnim = "_WUJUSUPERCHARGED2", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASECRIT", OverrideAnim = "_WUJUSUPERCHARGEDCRIT",
      OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASEPASSIVE", OverrideAnim = "_WUJUSUPERCHARGEDPASSIVE",
      OwnerVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASE2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASECRIT", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "_WUJUBASEPASSIVE", OwnerVar = "Owner" } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Extra", Effect = 3, SpellName = "WujuStyle", LevelVar = "Level" } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 2, SpellName = "WujuStyle", LevelVar = "Level" } },
        { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent", MathOp = MO_MULTIPLY } },
        { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
        { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Part",
            MathOp = MO_MULTIPLY } },
        { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Extra",
            MathOp = MO_ADD } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
            DamageVar = "Extra", DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0,
            PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
      } },
    } },
  } },
}

-- NOT RETAIL, Reconstruction (3.12.0.258): the client ships OuterTurretBonus with its name (TurretInitialArmor) and icon only. V3.10: "Outer turrets now
-- gain 60 bonus armor at the start of the game, which starts decaying after 4 minutes have passed and finishes decaying 4 minutes later." Riot's
-- 3.12.0.258 replays: 120 armor on the record's 60 until 4:00, then one point less every 4 s (119 at 4:04) down to 60 at 8:00.
BuffName = "TurretInitialArmor"
BuffTextureName = "TurretInitialArmor.dds"
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Steps", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatArmorMod, TargetVar = "Owner", Delta = 60 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 4, TrackTimeVar = "LastStep", TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Steps", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
    { Function = BBIf, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Value2 = 60, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatArmorMod, TargetVar = "Owner", Delta = -1 } },
    } },
  } },
}

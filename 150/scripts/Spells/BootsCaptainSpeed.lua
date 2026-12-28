-- NOT RETAIL. BootsCaptainSpeed, what the Captain enchantment gives (3.12): 20% movement speed to an allied minion, 8% to an allied
-- champion who moves towards the holder (wiki, 2013). "Towards" is read as getting closer since the last look, a quarter second before
-- (Reconstruction).
PersistsThroughDeath = true
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Attacker", DestVar = "LastDistance",
      DestVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.25, TrackTimeVar = "LastLook",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = false }, SubBlocks = {
    { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Attacker", DestVar = "Distance" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0 } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "LastDistance", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Distance",
          Src2Value = 0, DestVar = "Closer", MathOp = MO_SUBTRACT } },
      { Function = BBIf, Params = { Src1Var = "Closer", Value2 = 5, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0.08 } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "InstanceVars", SrcValue = 0.2 } },
    } },
    { Function = BBSetVarInTable, Params = { DestVar = "LastDistance", DestVarTable = "InstanceVars", SrcVar = "Distance" } },
  } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
      DeltaVarTable = "InstanceVars" } },
}

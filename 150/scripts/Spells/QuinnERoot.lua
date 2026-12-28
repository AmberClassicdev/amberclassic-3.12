-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vault's slow: Effect1 percent of QuinnE, fading to nothing over its time.
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Left", DestVarTable = "InstanceVars", SrcValue = 1 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Full", DestVarTable = "InstanceVars", Effect = 1, SpellName = "QuinnE",
      LevelVar = "Level" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", DestVarTable = "InstanceVars", Effect = 3, SpellName = "QuinnE",
      LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Full", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = -0.01, DestVar = "Full",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Age", Src1Value = 0, Src2Var = "Time", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Part", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Part", Src2Value = 0, DestVar = "Part", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0, DestVar = "Part", MathOp = MO_MAX } },
  { Function = BBMath, Params = { Src1Var = "Full", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Part", Src2Value = 0,
      DestVar = "Slowed", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Slowed" } },
}

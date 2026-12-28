-- NOT RETAIL. MasteryScoutBuff, the buff a ward gets from mastery 721, Scout (3.12). The release ships it without code. Client text: "[client text]". 3.12 replays: the radius of the ward is 330 higher for its
--   first 5 seconds; the buff itself stays as long as the ward.
OnBuffActivateBuildingBlocks = {
  { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatBubbleRadiusMod, TargetVar = "Owner", Delta = 330 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Widened", DestVarTable = "InstanceVars", SrcValue = true } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Widened", Src1VarTable = "InstanceVars", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "LifeTime", CompareOp = CO_GREATER_THAN_OR_EQUAL, Value2 = 5 }, SubBlocks = {
      { Function = BBIncPermanentStat, Params = { Stat = IncPermanentFlatBubbleRadiusMod, TargetVar = "Owner", Delta = -330 } },
      { Function = BBSetVarInTable, Params = { DestVar = "Widened", DestVarTable = "InstanceVars", SrcValue = false } },
    } },
  } },
}

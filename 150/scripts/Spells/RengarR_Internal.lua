-- Rengar, Thrill of the Hunt: the wait between the cast and the stealth (see RengarR.lua). NOT RETAIL: written for Amberline
-- (150/scripts/README.md). The name is the 1.0.0.150 stub's, which preloads RengarNewPassiveBuff and RengarR.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 1, DestVar = "ReadyAt", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 3, DestVar = "LatestAt", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBRequireVar, Params = { RequiredVar = "Speed", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Duration", RequiredVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "CastFx", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Speed", DestVarTable = "NextBuffVars", SrcVar = "Speed", SrcVarTable = "InstanceVars" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Reach", DestVarTable = "NextBuffVars", SrcVar = "Reach", SrcVarTable = "InstanceVars" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "RengarR", BuffAddType = BUFF_REPLACE_EXISTING,
        StacksExclusive = true, BuffType = BUFF_Invisibility, MaxStack = 1, NumberOfStacks = 1, Duration = 0, DurationVar = "Duration",
        DurationVarTable = "InstanceVars", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },  { Function = BBElse, Params = {}, SubBlocks = {
    -- Dead during the wait: the fade the cast began is given back.
    { Function = BBPushCharacterFade, Params = { TargetVar = "Owner", FadeAmount = 1, fadeTime = 0.5, IDVar = "EndFade", IDVarTable = "CharVars" } },
  } },
}
BuffOnTakeDamageBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "ReadyAt", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "ReadyAt", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "ReadyAt", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "LatestAt", Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "ReadyAt", DestVarTable = "InstanceVars", MathOp = MO_MIN } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "ReadyAt", Src2VarTable = "InstanceVars", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}

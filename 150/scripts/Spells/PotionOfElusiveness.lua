-- NOT RETAIL. Elixir of Agility. Client text of 3.12: "[client text]" The value goes from the first number at level 1 to the second at level 18 in equal steps (Reconstruction: the text only gives
-- both ends). It is fixed when the elixir is drunk. The shop of 3.12 does not sell it.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "PotionofElusiveness_itm.troy"
AutoBuffActivateAttachBoneName = "C_Buffbone_Glb_Center_Loc"
PersistsThroughDeath = true
NonDispellable = true
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "PotionOfElusiveness",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 180, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 1, DestVar = "Steps", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 17, DestVar = "Steps", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 9, DestVar = "Gain", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Value = 15, DestVar = "Bonus", DestVarTable = "InstanceVars",
      MathOp = MO_ADD } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "Bonus", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Part",
      MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Part" } },
  { Function = BBIncStat, Params = { Stat = IncFlatCritChanceMod, TargetVar = "Owner", Delta = 0.08 } },
}

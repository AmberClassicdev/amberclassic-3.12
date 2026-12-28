-- NOT RETAIL. Ichor of Rage. Client text of 3.12: "[client text]" The value goes from the first number at level 1 to the second at level 18 in equal steps
-- (Reconstruction: the text only gives both ends). It is fixed when the elixir is drunk.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "PotionofGiantStrength_itm.troy"
AutoBuffActivateAttachBoneName = "C_Buffbone_Glb_Center_Loc"
PersistsThroughDeath = true
NonDispellable = true
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ElixirOfRage",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 240, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 1, DestVar = "Steps", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 17, DestVar = "Steps", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 20, DestVar = "Gain", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Value = 20, DestVar = "Bonus", DestVarTable = "InstanceVars",
      MathOp = MO_ADD } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatPhysicalDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBMath, Params = { Src1Var = "Bonus", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Part",
      MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Part" } },
}
BuffOnPreDealDamageBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_TURRET }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Value = 1.15, DestVar = "DamageAmount",
        MathOp = MO_MULTIPLY } },
  } },
}

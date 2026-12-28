-- NOT RETAIL. Elixir of Brilliance. Client text of 3.12: "[client text]" The value goes from the first number at level 1 to the second at level 18 in equal steps (Reconstruction: the text only gives
-- both ends). It is fixed when the elixir is drunk. Riot's 3.12 replays: type 2, 180 seconds.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
AutoBuffActivateEffect = "PotionofBrilliance_itm.troy"
AutoBuffActivateAttachBoneName = "C_Buffbone_Glb_Center_Loc"
PersistsThroughDeath = true
NonDispellable = true
TargetExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "PotionOfBrilliance",
      BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 180, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Level", Src1Value = 0, Src2Value = 1, DestVar = "Steps", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 17, DestVar = "Steps", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Steps", Src1Value = 0, Src2Value = 15, DestVar = "Gain", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Value = 25, DestVar = "Bonus", DestVarTable = "InstanceVars",
      MathOp = MO_ADD } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Bonus",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
}

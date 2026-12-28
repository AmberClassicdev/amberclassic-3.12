-- NOT RETAIL. Barrier (SummonerBarrier) at its 3.12 figures; the release ships no code.
-- Client text: "[client text]" Mastery 611: "Barrier: Increases shield
--   amount by 20". Patch notes V1.0.0.152, Summoner Spells: "Cooldown increased to 210 seconds from 125", "Shield amount reduced to 95 + 20
--   per level", "Shield duration reduced to 2 seconds from 4 seconds".
-- The numbers of the tooltip and the cooldowns are those of the 3.12 replays (summoner slots, all masteries). The buff is type 2 and lasts
--   2 seconds there. summoner_barrier_activate.troy is played at the cast and summoner_barrier.troy for as long as the shield holds (the
--   names say so); the shield takes every kind of damage. Its bookkeeping follows the shipped shields (BlindMonkWOneShield).
NotSingleTargetSpell = true
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
IsDamagingSpell = false
BuffTextureName = "SummonerBarrier.dds"
BuffName = "SummonerBarrier"
OnPreDamagePriority = 3
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "ShieldAmount", RequiredVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "summoner_barrier.troy", BoneName = "BUFFBONE_GLB_GROUND_LOC", Flags = 0, EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = false, BindFlexToOwnerPAR = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBIncreaseShield, Params = { UnitVar = "Owner", AmountVar = "ShieldAmount", AmountVarTable = "InstanceVars", Amount = 0, MagicShield = true, PhysicalShield = true } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "ShieldAmount", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBRemoveShield, Params = { UnitVar = "Owner", AmountVar = "ShieldAmount", AmountVarTable = "InstanceVars", Amount = 0, MagicShield = true, PhysicalShield = true } },
  } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "ShieldAmount", Src2VarTable = "InstanceVars", Src2Value = 0, MathOp = MO_MIN, DestVar = "Absorbed" } },
  { Function = BBMath, Params = { Src1Var = "ShieldAmount", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Absorbed", Src2Value = 0, MathOp = MO_SUBTRACT, DestVarTable = "InstanceVars", DestVar = "ShieldAmount" } },
  { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Absorbed", Src2Value = 0, MathOp = MO_SUBTRACT, DestVar = "DamageAmount" } },
  { Function = BBReduceShield, Params = { UnitVar = "Owner", AmountVar = "Absorbed", Amount = 0, MagicShield = true, PhysicalShield = true } },
  { Function = BBIf, Params = { Src1VarTable = "InstanceVars", Src1Var = "ShieldAmount", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}
SpellUpdateTooltipBuildingBlocks = {
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ShieldAmount", SrcValueByLevel = { 115, 135, 155, 175, 195, 215, 235, 255, 275, 295, 315, 335, 355, 375, 395, 415, 435, 455 } } },
  { Function = BBIf, Params = { Src1Var = "defensiveMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { DestVar = "ShieldAmount", MathOp = MO_ADD, Src1Var = "ShieldAmount", Src1Value = 0, Src2Value = 20 } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "ShieldAmount", Index = 1, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
  { Function = BBSetVarInTable, Params = { DestVar = "BaseCooldown", SrcValue = 210 } },
  { Function = BBIf, Params = { Src1Var = "SummonerCooldownBonus", Src1VarTable = "AvatarVars", Value2 = 0, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src2Var = "SummonerCooldownBonus", Src2VarTable = "AvatarVars", Src1Value = 1, Src2Value = 0, DestVar = "CooldownMultiplier", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "BaseCooldown", Src2Var = "CooldownMultiplier", Src1Value = 0, Src2Value = 0, DestVar = "BaseCooldown", MathOp = MO_MULTIPLY } },
  } },
  { Function = BBSetSpellToolTipVar, Params = { Value = 0, ValueVar = "BaseCooldown", Index = 2, SlotNumber = 0, SlotNumberVar = "SpellSlot", SlotType = SpellSlots, SlotBook = SPELLBOOK_SUMMONER, TargetVar = "Attacker" } },
}
AdjustCooldownBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "BaseCooldown", SrcValue = 210 } },
  { Function = BBIf, Params = { Src1Var = "SummonerCooldownBonus", Src1VarTable = "AvatarVars", Value2 = 0, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src2Var = "SummonerCooldownBonus", Src2VarTable = "AvatarVars", Src1Value = 1, Src2Value = 0, DestVar = "CooldownMultiplier", MathOp = MO_SUBTRACT } },
    { Function = BBMath, Params = { Src1Var = "BaseCooldown", Src2Var = "CooldownMultiplier", Src1Value = 0, Src2Value = 0, DestVar = "BaseCooldown", MathOp = MO_MULTIPLY } },
  } },
  { Function = BBSetReturnValue, Params = { SrcVar = "BaseCooldown" } },
}
TargetExecuteBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "summoner_cast.troy", Flags = 0, EffectIDVar = "CastParticle", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = false, BindFlexToOwnerPAR = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "summoner_barrier_activate.troy", BoneName = "BUFFBONE_GLB_GROUND_LOC", Flags = 0, EffectIDVar = "ActivateParticle", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, PersistsThroughReconnect = false, BindFlexToOwnerPAR = false, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ShieldAmount", DestVarTable = "NextBuffVars", SrcValueByLevel = { 115, 135, 155, 175, 195, 215, 235, 255, 275, 295, 315, 335, 355, 375, 395, 415, 435, 455 } } },
  { Function = BBIf, Params = { Src1Var = "defensiveMastery", Src1VarTable = "AvatarVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { DestVar = "ShieldAmount", MathOp = MO_ADD, Src1Var = "ShieldAmount", Src1Value = 0, Src2Value = 20, DestVarTable = "NextBuffVars", Src1VarTable = "NextBuffVars" } },
  } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SummonerBarrier", BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
PreLoadBuildingBlocks = {
  { Function = BBPreloadParticle, Params = { Name = "summoner_barrier.troy" } },
  { Function = BBPreloadParticle, Params = { Name = "summoner_barrier_activate.troy" } },
  { Function = BBPreloadParticle, Params = { Name = "summoner_cast.troy" } },
}

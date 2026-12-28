-- NOT RETAIL. Seraph's Embrace. Client text of 3.12: "[client text]"
-- Effects of the replays: spectral_fury_cas on the holder with the cast (12 uses of 12), SteamGolemShield_hit on the holder with each hit the
-- shield takes.
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = true
NonDispellable = true
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemSeraphsEmbrace", Src = 120 } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Mana", OwnerVar = "Owner", Function = GetPAR, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Mana", Src1Value = 0, Src2Value = 0.2, DestVar = "Spent", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Spent", Src1Value = 0, Src2Value = 150, DestVar = "Shield", DestVarTable = "NextBuffVars",
      MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Spent", Src1Value = 0, Src2Value = -1, DestVar = "Cost", MathOp = MO_MULTIPLY } },
  { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_MANA, DeltaVar = "Cost" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemSeraphsEmbrace",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnPreDamagePriority = 3
DoOnPreDamageInExpirationOrder = true
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Shield", RequiredVarTable = "InstanceVars" } },
  { Function = BBIncreaseShield, Params = { UnitVar = "Owner", AmountVar = "Shield", AmountVarTable = "InstanceVars", Amount = 0,
      MagicShield = true, PhysicalShield = true } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "spectral_fury_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Nothing", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "seraphsembrace_shield.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Shield", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBRemoveShield, Params = { UnitVar = "Owner", AmountVar = "Shield", AmountVarTable = "InstanceVars", Amount = 0,
        MagicShield = true, PhysicalShield = true } },
  } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Particle", EffectIDVarTable = "InstanceVars" } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "SteamGolemShield_hit.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Nothing", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Before", SrcVar = "Shield", SrcVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Shield", Src1VarTable = "InstanceVars", Src2Var = "DamageAmount",
      CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Shield", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "DamageAmount",
        Src2Value = 0, DestVar = "Shield", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
    { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
    { Function = BBMath, Params = { Src1Var = "Before", Src1Value = 0, Src2Var = "Shield", Src2VarTable = "InstanceVars", Src2Value = 0,
        DestVar = "Used", MathOp = MO_SUBTRACT } },
    { Function = BBReduceShield, Params = { UnitVar = "Owner", AmountVar = "Used", Amount = 0, MagicShield = true, PhysicalShield = true } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Shield", Src2VarTable = "InstanceVars",
        Src2Value = 0, DestVar = "DamageAmount", MathOp = MO_SUBTRACT } },
    { Function = BBSetVarInTable, Params = { DestVar = "Shield", DestVarTable = "InstanceVars", SrcValue = 0 } },
    { Function = BBReduceShield, Params = { UnitVar = "Owner", AmountVar = "Before", Amount = 0, MagicShield = true, PhysicalShield = true } },
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}

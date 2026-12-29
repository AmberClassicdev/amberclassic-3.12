-- Lulu, Help, Pix!: the shield on an ally champion (see LuluE.lua). NOT RETAIL: written for Amberline.
-- The shield follows the shipped BlindMonkWOneShield.
-- lulu_e_shield_01.troy comes with the buff and goes with it (3.11 and 3.12 replays: 20 of 20, bound to the shielded unit, Lulu as caster).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "lulu_e_shield_01.troy", BindObjectVar = "Owner", TargetObjectVar = "Nothing", Flags = 0,
      EffectIDVar = "ShieldFx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBRequireVar, Params = { RequiredVar = "ShieldAbsorb", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, ValueVar = "ShieldAbsorb", ValueVarTable = "InstanceVars", Index = 1 } },
  { Function = BBIncreaseShield, Params = { UnitVar = "Owner", AmountVar = "ShieldAbsorb", AmountVarTable = "InstanceVars", Amount = 0,
      MagicShield = true, PhysicalShield = true } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "ShieldFx", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "ShieldAbsorb", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBRemoveShield, Params = { UnitVar = "Owner", AmountVar = "ShieldAbsorb", AmountVarTable = "InstanceVars", Amount = 0,
        MagicShield = true, PhysicalShield = true } },
  } },
}
BuffOnPreDamageBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "OldShield", DestVarTable = "InstanceVars", SrcVar = "ShieldAbsorb", SrcVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "ShieldAbsorb", Src1VarTable = "InstanceVars", Src2Var = "DamageAmount", CompareOp = CO_GREATER_THAN_OR_EQUAL },
    SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "ShieldAbsorb", Src1VarTable = "InstanceVars", Src2Var = "DamageAmount", Src1Value = 0, Src2Value = 0,
        DestVar = "ShieldAbsorb", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
    { Function = BBSetVarInTable, Params = { DestVar = "DamageAmount", SrcValue = 0 } },
    { Function = BBMath, Params = { Src1Var = "OldShield", Src1VarTable = "InstanceVars", Src2Var = "ShieldAbsorb", Src2VarTable = "InstanceVars",
        Src1Value = 0, Src2Value = 0, DestVar = "OldShield", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
    { Function = BBReduceShield, Params = { UnitVar = "Owner", AmountVar = "OldShield", AmountVarTable = "InstanceVars", Amount = 0,
        MagicShield = true, PhysicalShield = true } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src2Var = "ShieldAbsorb", Src2VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0,
        DestVar = "DamageAmount", MathOp = MO_SUBTRACT } },
    { Function = BBSetVarInTable, Params = { DestVar = "ShieldAbsorb", DestVarTable = "InstanceVars", SrcValue = 0 } },
    { Function = BBReduceShield, Params = { UnitVar = "Owner", AmountVar = "OldShield", AmountVarTable = "InstanceVars", Amount = 0,
        MagicShield = true, PhysicalShield = true } },
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
}

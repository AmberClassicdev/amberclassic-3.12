-- NOT RETAIL: written for Amberline (150/scripts/README.md). Dark Passage's shield, 4 s, against damage of any type. Thresh_W_Shield_break
-- is drawn when the time runs out, not when damage breaks it (Riot: 44 shields that lasted 4 s, none of the 32 that ended sooner).
OnPreDamagePriority = 3
DoOnPreDamageInExpirationOrder = true
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Shield", RequiredVarTable = "InstanceVars" } },
  { Function = BBIncreaseShield, Params = { UnitVar = "Owner", AmountVar = "Shield", AmountVarTable = "InstanceVars", Amount = 0,
      MagicShield = true, PhysicalShield = true } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_W_Shield.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Shield", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBRemoveShield, Params = { UnitVar = "Owner", AmountVar = "Shield", AmountVarTable = "InstanceVars", Amount = 0,
        MagicShield = true, PhysicalShield = true } },
  } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Expired", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Thresh_W_Shield_break.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
}
BuffOnPreDamageBuildingBlocks = {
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

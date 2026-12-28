-- NOT RETAIL: written for Amberline (150/scripts/README.md). Denting Blows: Effect2 percent more attack speed for 4 s.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "WLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Haste", DestVarTable = "InstanceVars", Effect = 2, SpellName = "ViW",
      LevelVar = "WLevel" } },
  { Function = BBMath, Params = { Src1Var = "Haste", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Haste",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Attack_Speed_Buff.troy", BindObjectVar = "Owner", BoneName = "L_HAND",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Attack_Speed_Buff.troy", BindObjectVar = "Owner", BoneName = "R_HAND",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "VI_E_AttackSpeed_Knuckles.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste",
      DeltaVarTable = "InstanceVars" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  -- 3.12 replays: the knuckles go with the other two (789 of 789).
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars" } },
}

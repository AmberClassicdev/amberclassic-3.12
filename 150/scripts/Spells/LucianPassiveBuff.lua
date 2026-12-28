-- NOT RETAIL: written for Amberline (150/scripts/README.md). Lightslinger is armed, 6.5 s (Riot): his next attack is LucianPassiveAttack
-- (attack slot 2, slot 8 when it crits: 193 and 18 of the armed attacks in the 3.12 replays) and a second shot follows it.
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Slot1 = 2, CritSlot = 8, MissileSpellName = "LucianPassiveAttack" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_P_buf.troy", BindObjectVar = "Owner",
      BoneName = "Buffbone_Cstm_Lightgun", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx0", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_P_buf.troy", BindObjectVar = "Owner",
      BoneName = "Buffbone_Cstm_Darkgun", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Clear = true } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx0", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
}
BuffOnLaunchAttackBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 0.2, DestVar = "LucianShotAt", DestVarTable = "CharVars",
      MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "LucianShotOn", DestVarTable = "CharVars", SrcVar = "Target" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "LucianShotTo", PositionVarTable = "CharVars" } },
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}

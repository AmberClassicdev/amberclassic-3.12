-- NOT RETAIL: written by hand for 1.0.0.150 (the 150 client ships this script with its PreLoad only).
-- Crippling Strike's slow: InstanceVars.MoveSpeedMod (negative) on movement speed (multiplicative, as Hamstring) and attack speed.
OnBuffActivateBuildingBlocks = {
  -- 3.12 replays: on the foot of the unit struck, no target (99).
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "darius_w_tar.troy", Flags = 0, EffectIDVar = "Fx312", BoneName = "R_BuffBone_Glb_Foot_Loc", TargetObjectVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
}

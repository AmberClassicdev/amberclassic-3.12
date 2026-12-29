-- Lulu, Whimsy on an ally (see LuluW.lua). NOT RETAIL: written for Amberline.
-- lulu_w_buf_01.troy (on the root bone) and lulu_w_buf_02.troy come with the buff and go with it (3.11 and 3.12 replays: 8 of 8).
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "lulu_w_buf_01.troy", BindObjectVar = "Owner", BoneName = "root", TargetObjectVar = "Nothing", Flags = 0,
      EffectIDVar = "Dust", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "lulu_w_buf_02.troy", BindObjectVar = "Owner", TargetObjectVar = "Nothing", Flags = 0,
      EffectIDVar = "Glitter", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBRequireVar, Params = { RequiredVar = "Speed", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Power", RequiredVarTable = "InstanceVars" } },
  -- On herself she runs with Run3, set in the cast's frame (Riot's 1.0.0.150 to 152 replays: 114 of 117); LuluPassiveRun.lua takes it off.
  { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run3", OwnerVar = "Owner" } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Dust", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glitter", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMovementSpeedMod, TargetVar = "Owner", DeltaVar = "Speed", DeltaVarTable = "InstanceVars",
      Delta = 0 } },
  { Function = BBIncStat, Params = { Stat = IncFlatMagicDamageMod, TargetVar = "Owner", DeltaVar = "Power", DeltaVarTable = "InstanceVars",
      Delta = 0 } },
}

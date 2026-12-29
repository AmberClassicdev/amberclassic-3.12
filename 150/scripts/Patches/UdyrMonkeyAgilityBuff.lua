-- NOT RETAIL. UdyrMonkeyAgilityBuff (1.0.0.132 script) with the V3.5 change to Monkey's Agility: "Now grants 5 movement speed per stack".
-- Each stack runs this hook.
Patches = {
  { Global = "BuffOnUpdateStatsBuildingBlocks", Append = {
      { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 5 } },
  } },
  -- 3.11 and 3.12 replays: UdyrBuff on both hands (506 pairs of 506), not on the ground.
  { Global = "OnBuffActivateBuildingBlocks", Function = "BBSpellEffectCreate", Where = { EffectName = "UdyrBuff.troy" }, Count = 1,
    Set = { BoneName = "R_BUFFBONE_GLB_HAND_LOC", TargetObjectVar = "Owner" } },
  { Global = "OnBuffActivateBuildingBlocks", Append = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", BoneName = "L_BUFFBONE_GLB_HAND_LOC", EffectName = "UdyrBuff.troy", Flags = 0, EffectIDVar = "Left312",
        EffectIDVarTable = "InstanceVars", TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Global = "OnBuffDeactivateBuildingBlocks", Append = {
    { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Left312", EffectIDVarTable = "InstanceVars" } },
  } },
}

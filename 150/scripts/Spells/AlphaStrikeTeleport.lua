-- NOT RETAIL: written for Amberline (150/scripts/README.md). Master Yi comes back 75 in front of the first unit struck (Riot), or stays
-- where he cast from when it is gone (wiki). A champion there is attacked at once.
-- On his next update every unit struck takes its damage, all in the same moment (Riot: 119 strikes on several units in the 3.11 and 3.12
-- replays, 0.03 s apart at most, 0 to 0.27 s after the strike ended).
SelfExecuteBuildingBlocks = {
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 3000,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes AffectUntargetable ", IteratorVar = "Unit",
      BuffNameFilter = "AlphaStrikeMarker", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "AlphaStrikeMarker" }, SubBlocks = {
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Unit", Distance = 75, OffsetAngle = 0, PositionVar = "Spot" } },
      { Function = BBTeleportToPosition, Params = { OwnerVar = "Owner", CastPositionName = "Spot" } },
      { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "Unit" } },
      { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBIssueOrder, Params = { WhomToOrderVar = "Owner", TargetOfOrderVar = "Unit", Order = AI_ATTACKTO } },
      } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "AlphaStrikeMarker",
          ResetDuration = 0 } },
    } },
  } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AlphaStrikeTeleport",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 0.25,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_Q_End.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 3000,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes AffectUntargetable ", IteratorVar = "Unit",
      BuffNameFilter = "AlphaStrikeTarget", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "AlphaStrikeTarget",
        ResetDuration = 0 } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 3000,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes AffectUntargetable ", IteratorVar = "Unit",
      BuffNameFilter = "AlphaStrikeTarget", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "AlphaStrikeTarget",
        ResetDuration = 0 } },
  } },
}

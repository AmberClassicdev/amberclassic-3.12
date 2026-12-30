-- Varus, Chain of Corruption: the root, and the spread from the rooted champion (see VarusR.lua). NOT RETAIL: written for Amberline
-- (150/scripts/README.md). The 1.0.0.150 stub shows VarusRMissileEnd on the champion by itself (AutoBuffActivateEffect) and preloads
-- VarusRHit. As the root lands, every other enemy champion of Varus within 550 that was not struck gets a tendril (VarusRSecondary). One look
-- only: the 104 tendrils of the 3.11 to 3.13 replays (216 roots) all left within 0.01 s of a root, none during the 2 s it holds.
-- One look around the rooted champion.
local Spread = {
  { Function = BBSetVarInTable, Params = { DestVar = "Varus", SrcVar = "Attacker" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Reach", SrcValue = 550 } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Varus", CenterVar = "Owner", Range = 0, RangeVar = "Reach",
      Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", BuffNameFilter = "VarusRImmune", InclusiveBuffFilter = false }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Varus", BuffName = "VarusRSecondary" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Source", DestVarTable = "NextBuffVars", SrcVar = "Owner" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Varus", BuffName = "VarusRSecondary", BuffAddType = BUFF_REPLACE_EXISTING,
          StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0,
          CanMitigateDuration = false, IsHiddenOnClient = true } },
      -- What the champion sees of it (Riot replays 1.0.0.151 and 152, 23 of 23): VarusRSecondary is hidden, VarusRTooltip is the icon.
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Varus", BuffName = "VarusRTooltip", BuffAddType = BUFF_REPLACE_EXISTING,
          StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1, Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0,
          CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "VarusRHit.troy", Flags = 0, EffectIDVar = "Fx",
      TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  -- Also 83 of 83 VarusRSecondary in VarusRRoot's own frame in the 1.0.0.146 to 152 replays.
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = Spread },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
}

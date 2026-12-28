-- NOT RETAIL. Twin Shadows. Client text of 3.12: "[client text]" Riot's 3.12 replays: two units SeekerWraith with the skin LesserWraith, next to the user, that both
-- follow the same champion when only one is there. Wiki, October 2013: speed 450, so 2700 at most; a stealthed champion is not chosen, but
-- one already followed stays followed. Reconstruction: contact at 100 (about 95 measured in one replay).
-- Search range: the client text gives none; in a 3.12 replay a ghost goes for a champion 3613 away from the user; wiki, November 2012 to
-- May 2013: "technically unlimited", and no later patch note up to 3.12 changes it. 2700 is only how far a ghost can run in 6 seconds.
-- A ghost ends on the first enemy champion it touches, not only on the one it follows: twice in the 3.12 replays (a ghost after KogMaw slows
-- Gangplank, a ghost after Leona slows Ezreal, both about 95 away).
-- The ghosts pass through units: the eight ghosts of a 3.12 replay carry the Ghosted state from their first state update on.
-- Not proven: what Riot did with no living enemy champion outside stealth. Here no ghost appears.
DoesntTriggerSpellCasts = true
PersistsThroughDeath = true
SelfExecuteBuildingBlocks = {
  { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SpellName = "ItemWraithCollar", Src = 120 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
  { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 25000,
      Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 5, InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Unit", BuffName = "Stealth" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Found", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Second", SrcVar = "Unit" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 2 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "First", SrcVar = "Unit" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Second", SrcVar = "Unit" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
      } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 50, OffsetAngle = 45, PositionVar = "Spot" } },
    { Function = BBSpawnMinion, Params = { Name = "SeekerWraith", Skin = "LesserWraith", PosVar = "Spot", Team = TEAM_CASTER,
        TeamVar = "TeamID", Stunned = false, Rooted = false, Silenced = true, Invulnerable = false, MagicImmune = false,
        IgnoreCollision = true, Placemarker = false, VisibilitySize = 10, DestVar = "Ghost", GoldRedirectTargetVar = "Owner" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Prey", DestVarTable = "NextBuffVars", SrcVar = "First" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Ghost", AttackerVar = "Owner", BuffName = "ItemWraithCollar",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 6, BuffVarsTable = "NextBuffVars", TickRate = 0.1, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 50, OffsetAngle = -45, PositionVar = "Spot" } },
    { Function = BBSpawnMinion, Params = { Name = "SeekerWraith", Skin = "LesserWraith", PosVar = "Spot", Team = TEAM_CASTER,
        TeamVar = "TeamID", Stunned = false, Rooted = false, Silenced = true, Invulnerable = false, MagicImmune = false,
        IgnoreCollision = true, Placemarker = false, VisibilitySize = 10, DestVar = "Ghost", GoldRedirectTargetVar = "Owner" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Prey", DestVarTable = "NextBuffVars", SrcVar = "Second" } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Ghost", AttackerVar = "Owner", BuffName = "ItemWraithCollar",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 6, BuffVarsTable = "NextBuffVars", TickRate = 0.1, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Prey", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Done", DestVarTable = "InstanceVars", SrcValue = false } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetTargetable } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetInvulnerable } },
  { Function = BBGetStat, Params = { Stat = GetMovementSpeed, TargetVar = "Owner", DestVar = "Speed" } },
  { Function = BBMath, Params = { Src1Value = 450, Src2Var = "Speed", Src2Value = 0, DestVar = "SpeedGap", DestVarTable = "InstanceVars",
      MathOp = MO_SUBTRACT } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "wraith_trail_green.troy", BindObjectVar = "Owner",
      EffectNameForOtherTeam = "wraith_trail_red.troy", BoneName = "Root", TargetObjectVar = "Owner", TargetBoneName = "Root", Flags = 0,
      EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_OWNER, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "mordekeiser_cotg_skin.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Skin", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatMovementSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "SpeedGap",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Done", Src1VarTable = "InstanceVars", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Prey", SrcVarTable = "InstanceVars" } },
    { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 100,
          Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 1, InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Unit", DestVar = "Gap" } },
        { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 100, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "Unit" } },
        } },
      } },
      { Function = BBDistanceBetweenObjects, Params = { ObjectVar1 = "Owner", ObjectVar2 = "Prey", DestVar = "Gap" } },
      { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 100, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Done", DestVarTable = "InstanceVars", SrcValue = true } },
        { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars" } },
        { Function = BBGetUnitPosition, Params = { UnitVar = "Prey", PositionVar = "Spot" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "wraith_collar_tar.troy", BindObjectVar = "Nothing", PosVar = "Spot",
            TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
        { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Holder" } },
        { Function = BBBreakSpellShields, Params = { TargetVar = "Prey" } },
        { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.4 } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Holder", BuffName = "ItemWraithCollarSlow",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Holder", BuffName = "ItemWraithCollarSight",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 2.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBGetUnitPosition, Params = { UnitVar = "Prey", PositionVar = "Goal" } },
        { Function = BBIssueOrder, Params = { WhomToOrderVar = "Owner", TargetOfOrderVar = "Goal", Order = AI_MOVETO } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Skin", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetInvulnerable } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Owner", Damage = 10000,
        DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_INTERNALRAW, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}

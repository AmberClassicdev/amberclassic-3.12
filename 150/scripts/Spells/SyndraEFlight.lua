-- Syndra, Scatter the Weak: a Dark Sphere being pushed (see SyndraEMissile.lua). NOT RETAIL: written for Amberline (150/scripts/README.md).
-- The sphere flies straight away from InstanceVars.PushFrom to PushReach from it, with its trail (Syndra_E_trail, Syndra_E5_trail at rank 5:
-- SyndraEMissile's stub preloads both). The sphere stuns each enemy it passes (within 120 of it, choice): Syndra_E_impact, Effect2 seconds, the
-- damage if the wave did not hit it (SyndraEStruck), once a cast (SyndraEImmunity). Riot sent no missile with the sphere, and no buff of this
-- name (186 pushes): it stays on the server, and SyndraEMissile and SyndraEDebuff leave the sphere with it.
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "PushFrom", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "PushReach", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Level", RequiredVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Level", Src1VarTable = "InstanceVars", Value2 = 5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Syndra_E5_trail.troy", Flags = 0, EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars",
        TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
        FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "Syndra_E_trail.troy", Flags = 0, EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars",
        TargetObjectVar = "Owner", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
        FacesTarget = false } },
  } },
  { Function = BBMoveAway, Params = { UnitVar = "Owner", AwayFromVar = "PushFrom", AwayFromVarTable = "InstanceVars", Distance = 0,
      DistanceVar = "PushReach", DistanceVarTable = "InstanceVars", Speed = 2000, Gravity = 0, IdealDistance = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Trail", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "SyndraEMissile" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "SyndraEDebuff" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0, TrackTimeVar = "LastScan", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Attacker", CenterVar = "Owner", Range = 120,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Attacker", BuffName = "SyndraEImmunity" }, SubBlocks = {
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
            OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Attacker", BuffName = "SyndraEStruck" }, SubBlocks = {
          { Function = BBGetSpellEffect, Params = { DestVar = "Damage", SpellName = "SyndraE", Effect = 1, LevelVar = "ELevel" } },
          { Function = BBGetSpellEffect, Params = { DestVar = "Ratio", SpellName = "SyndraE", DataField = "Coefficient" } },
          { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
          { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Unit", Damage = 0,
              DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1, SpellDamageRatio = 0,
              SpellDamageRatioVar = "Ratio", PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        } },
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Unit", EffectName = "Syndra_E_impact.troy", Flags = 0, EffectIDVar = "ImpactFx",
            TargetObjectVar = "Unit", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
            FacesTarget = false } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Stun", SpellName = "SyndraE", Effect = 2, LevelVar = "ELevel" } },
        -- Riot's 3.11 server, 142 hits: SyndraEMarker (hidden, like the hop) for 2 s, the stun, then SyndraEBump, a hop away from Syndra (gravity 20, most often 100 long in 0.24 s).
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Attacker", BuffName = "SyndraEMarker",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1, NumberOfStacks = 1, Duration = 2,
            BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
        { Function = BBApplyStun, Params = { AttackerVar = "Attacker", TargetVar = "Unit", Duration = 0, DurationVar = "Stun" } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBGetUnitPosition, Params = { UnitVar = "Attacker", PositionVar = "From" } },
          { Function = BBGetUnitPosition, Params = { UnitVar = "Unit", PositionVar = "At" } },
          { Function = BBDistanceBetweenPoints, Params = { DestVar = "Knock", Point1Var = "From", Point2Var = "At" } },
          { Function = BBMath, Params = { Src1Var = "Knock", Src1Value = 0, Src2Value = 100, DestVar = "Knock", MathOp = MO_ADD } },
          { Function = BBGetOffsetAngle, Params = { UnitVar = "Attacker", OffsetPointVar = "Unit", OutputAngleVar = "Angle" } },
          { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Attacker", Distance = 0, DistanceVar = "Knock", OffsetAngle = 0,
              OffsetAngleVar = "Angle", PositionVar = "Destination", PositionVarTable = "NextBuffVars" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Attacker", BuffName = "SyndraEBump",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1, Duration = 0.25,
              BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
        } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Attacker", BuffName = "SyndraEImmunity",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1, Duration = 1,
            BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      } },
    } },
  } },
}
-- Riot takes SyndraEMissile and SyndraEDebuff off the sphere when it stops (about 0.26 s, 3.11). This buff stays 0.1 s more: a unit the wave
-- pushes ahead of the sphere is met at its last point (choice).
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "SyndraEMissile" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Attacker", BuffName = "SyndraEDebuff" } },
}

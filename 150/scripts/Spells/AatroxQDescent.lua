-- NOT RETAIL: written for Amberline (150/scripts/README.md). Down on the point in 0.215 s (Riot). Enemies within CastRadiusSecondary (275;
-- Riot: hits up to 349, bodies included) take Effect1 (+ Coefficient x bonus attack damage); those within Effect4 (225) are thrown up for
-- Effect5 s: 10 back at 10 with gravity 20. IdealDistance keeps the flight at 1 s, and so its height, when a wall moves the landing (Riot:
-- 121 throws, none longer than 1.0 s, 23 to 37 units at 24 to 37 when the landing is further).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Aim", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Down", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "Aim", PointVarTable = "InstanceVars",
      DestVar = "Way" } },
  { Function = BBMath, Params = { Src1Var = "Way", Src1Value = 0, Src2Value = 0.215, DestVar = "Speed", MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Var = "Speed", Src1Value = 0, Src2Value = 50, DestVar = "Speed", MathOp = MO_MAX } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Aim", TargetVarTable = "InstanceVars", Speed = 0, SpeedVar = "Speed",
      Gravity = 0, MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
      MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
}
BuffOnMoveSuccessBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Down", DestVarTable = "InstanceVars", SrcValue = 1 } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
  { Function = BBIf, Params = { Src1Var = "Down", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "AatroxQ_Land.troy", BindObjectVar = "Nothing", PosVar = "Here",
          BoneName = "BUFFBONE_GLB_GROUND_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = true, FacesTarget = true } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Radius", DataField = "CastRadiusSecondary", SpellName = "AatroxQ" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Middle", Effect = 4, SpellName = "AatroxQ", LevelVar = "Level" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 5, SpellName = "AatroxQ", LevelVar = "Level" } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Here", Range = 0, RangeVar = "Middle",
          Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "AatroxQKnockup",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1,
            Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
            IsHiddenOnClient = false } },
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Unit", Distance = 10, OffsetAngle = 180, PositionVar = "Up" } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "AatroxQKnockup" }, SubBlocks = {
          { Function = BBMove, Params = { UnitVar = "Unit", TargetVar = "Up", Speed = 10, Gravity = 20, MoveBackBy = 0,
              MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
              IdealDistance = 10 } },
        } },
      } },
      { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Here", Range = 0, RangeVar = "Radius",
          Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
        { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
        { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "AatroxQ", LevelVar = "Level" } },
        { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "AatroxQ" } },
        { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
        { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
            DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
        { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
            MathOp = MO_ADD } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "AatroxQ_Hit.troy", BindObjectVar = "Unit", TargetObjectVar = "Unit",
            Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
            FacesTarget = false } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
            DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
            SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      } },
    } },
  } },
}

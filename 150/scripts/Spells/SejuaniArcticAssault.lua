-- NOT RETAIL: written for Amberline (150/scripts/README.md). Arctic Assault (Q), 3.12.0.258: she charges at 1000 (Riot) to the point, 650
-- away at most, and hits each unit she comes within 175 of once (the shipped 1.0.0.132 distance; Riot's hits were 67 to 206 away, 33 a step
-- included), looked for every 0.03 s: the replays' hits come at any moment of the charge, not on a quarter-second pass. Effect1 +
-- Coefficient x ability power + Effect3 percent of the unit's maximum health, that part at most Effect4 on monsters.
-- The first champion hit is thrown up and ends the charge; she then attacks it. Minions and monsters: Riot sent neither a buff nor a
-- movement for them, see SejuaniArcticAssaultMinion.
CanCastBuildingBlocks = {
  { Function = BBGetStatus, Params = { Status = GetCanMove, TargetVar = "Owner", DestVar = "CanMove" } },
  { Function = BBGetStatus, Params = { Status = GetCanCast, TargetVar = "Owner", DestVar = "CanCast" } },
  { Function = BBIf, Params = { Src1Var = "CanMove", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
  { Function = BBIf, Params = { Src1Var = "CanCast", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
}
SelfExecuteBuildingBlocks = {
  { Function = BBGetCastSpellTargetPos, Params = { DestVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRangeDisplayOverride", SpellName = "SejuaniArcticAssault" } },
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "TargetPos", DestVar = "Distance" } },
  { Function = BBIf, Params = { Src1Var = "Distance", Src2Var = "Reach", CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, DistanceVar = "Reach", OffsetAngle = 0,
        PositionVar = "TargetPos" } },
    { Function = BBSetVarInTable, Params = { DestVar = "Distance", SrcVar = "Reach" } },
  } },
  { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", DestVarTable = "NextBuffVars", SrcVar = "TargetPos" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniArcticAssault",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "TargetPos", RequiredVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell1", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_q_cas.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "Struck", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "TargetPos", SrcVar = "TargetPos", SrcVarTable = "InstanceVars" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "TargetPos", Speed = 1000, Gravity = 0, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = FACE_MOVEMENT_DIRECTION,
      IdealDistance = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 175,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Owner", BuffName = "SejuaniArcticAssaultMarker" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Hero", SrcValue = 0 } },
          { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Hero", SrcValue = 1 } },
          } },
          { Function = BBSetVarInTable, Params = { DestVar = "Go", SrcValue = 1 } },
          { Function = BBIf, Params = { Src1Var = "Hero", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Go", SrcValue = 0 } },
            } },
            { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
              { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_hit", ScaleTime = 0, TargetVar = "Owner", Loop = false,
                  Blend = false, Lock = true } },
              -- Replays (18 of 18): the clip is locked and let go 0.26 to 0.49 s later.
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "UnlockAnimation",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 0.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
          { Function = BBIf, Params = { Src1Var = "Go", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniArcticAssaultMarker",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
            { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
            { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
                SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
            { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
            { Function = BBMath, Params = { Src1Var = "FrostArmorEnd", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now",
                Src2Value = 0, DestVar = "Left", MathOp = MO_SUBTRACT } },
            { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
            { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 2, DestVar = "Left", MathOp = MO_ADD } },
            { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 6, DestVar = "Left", MathOp = MO_MIN } },
            { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "FrostArmorEnd",
                DestVarTable = "CharVars", MathOp = MO_ADD } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveStacks",
                BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 0, DurationVar = "Left", BuffVarsTable = "NextBuffVars", TickRate = 0,
                CanMitigateDuration = false, IsHiddenOnClient = false } },
            { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveDisplay",
                ResetDuration = 0 } },
            { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniPassiveDisplay",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                  NumberOfStacks = 1, Duration = 0, DurationVar = "Left", BuffVarsTable = "NextBuffVars", TickRate = 0,
                  CanMitigateDuration = false, IsHiddenOnClient = true } },
            } },
            { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
                SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
            { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "Side" } },
              { Function = BBIf, Params = { Src1Var = "Side", Value2 = TEAM_CHAOS, CompareOp = CO_EQUAL }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrostChaos",
                    BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
                    NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                    IsHiddenOnClient = false } },
              } },
              { Function = BBElse, Params = {}, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniFrost",
                    BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
                    NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                    IsHiddenOnClient = false } },
              } },
            } },
            { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "SejuaniArcticAssault",
                LevelVar = "Level" } },
            { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "SejuaniArcticAssault" } },
            { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
            { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
                DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
                MathOp = MO_ADD } },
            { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 3, SpellName = "SejuaniArcticAssault",
                LevelVar = "Level" } },
            { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Unit", Function = GetMaxHealth,
                PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Var = "Percent", Src2Value = 0, DestVar = "Part",
                MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0.01, DestVar = "Part", MathOp = MO_MULTIPLY } },
            { Function = BBGetTeamID, Params = { TargetVar = "Unit", DestVar = "UnitTeam" } },
            { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBGetSpellEffect, Params = { DestVar = "Most", Effect = 4, SpellName = "SejuaniArcticAssault",
                  LevelVar = "Level" } },
              { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Var = "Most", Src2Value = 0, DestVar = "Part",
                  MathOp = MO_MIN } },
            } },
            { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Damage",
                MathOp = MO_ADD } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
                DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
                SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
            { Function = BBIf, Params = { Src1Var = "Hero", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Struck", DestVarTable = "InstanceVars", SrcValue = 1 } },
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_arcticassault_impact_sound.troy", BindObjectVar = "Owner",
                  TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBStopMoveBlock, Params = { TargetVar = "Owner" } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniArcticAssaultChampion",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
              { Function = BBIssueOrder, Params = { WhomToOrderVar = "Owner", TargetOfOrderVar = "Unit", Order = AI_ATTACKTO } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "SejuaniArcticAssaultMinion",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
            } },
          } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
  } },
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_arctic_assault_cas_03.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "sejuani_q_tar.troy", BindObjectVar = "Owner", BoneName = "Spine3_Ride",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "SejuaniNorthernWinds" }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Flail_Loop2", ScaleTime = 0, TargetVar = "Owner", Loop = false,
        Blend = true, Lock = false } },
  } },
}

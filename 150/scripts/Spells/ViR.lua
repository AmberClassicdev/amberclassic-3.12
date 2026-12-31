-- NOT RETAIL: written for Amberline (150/scripts/README.md). Assault and Battery (R), 3.12.0.258. Vi runs the target down at 800, faster at
-- each quarter second (921, 1050, 1188, 1333: Riot), cannot be stopped or slowed, and pushes aside the enemies on her way, who take 75
-- percent (tooltip). She strikes it up for 1.25 s: see ViRDunkTargetSelf.
-- 3.11 to 3.13 replays (96 runs): every dash is sent to the target itself (158 of 158 with no distance kept; the 135 of the 4.17 replays is
-- later), 0.03 s after the run begins; she gets faster at each quarter second pass of her own, so the first time comes 0.02 to 0.26 s after
-- the start; she strikes as soon as the target is within 165 (134 to 165 between them in the 36 runs measured at the strike).
TargetExecuteBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSetVarInTable, Params = { DestVar = "ViRTarget", DestVarTable = "CharVars", SrcVar = "Target" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Rank", DestVarTable = "NextBuffVars", SrcVar = "Level" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Target", Duration = 0.5,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Sight312" } },
  { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Who" } },
  { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Jayce", CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViJayceSound",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViR",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1, Duration = 7,
      BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = true } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "ViRTrailAt", DestVarTable = "CharVars", SrcValue = 0 } },
  { Function = BBRequireVar, Params = { RequiredVar = "Rank", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "ViRTarget", SrcVarTable = "CharVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Prey", Duration = 5,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Sight1",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Prey", Duration = 6,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Sight2",
      BubbleIDVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Runs", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Next", SecondsVarTable = "InstanceVars" } },
  { Function = BBMath, Params = { Src1Var = "Next", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.03, DestVar = "Next",
      DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "FirstPass", DestVarTable = "InstanceVars", SrcVar = "ViPass", SrcVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "LastPass", DestVarTable = "InstanceVars", SrcValue = -1 } },
  { Function = BBSpellBuffRemoveType, Params = { TargetVar = "Owner", Type = BUFF_Slow } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Spell4_run", OwnerVar = "Owner" } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell4_run", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = false,
      Lock = true } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_target_Indicator_02.troy", BindObjectVar = "Prey",
      TargetObjectVar = "Prey", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_target_Indicator.troy", BindObjectVar = "Prey", TargetObjectVar = "Prey",
      Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_Laser_Target.troy", BindObjectVar = "Owner", BoneName = "Root",
      TargetObjectVar = "Prey", TargetBoneName = "Root", Flags = 0, EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
BuffOnAllowAddBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", Src2Var = "Attacker", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Fear, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Net, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Silence, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Sleep, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Slow, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Snare, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Stun, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Taunt, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Blind, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Suppression, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Polymorph, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Knockup, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Type", Value2 = BUFF_Knockback, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = false } },
    } },
  } },
}
-- An aura outlives its bearer in the engine: the run, its sight and the laser end with her.
BuffOnDeathBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "ViRTarget", SrcVarTable = "CharVars" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_DEAD }, SubBlocks = {
    { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 250,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Prey", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Owner", BuffName = "ViRKnockback" }, SubBlocks = {
          { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViRKnockback",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
          { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "ViPassiveReady", Src2VarTable = "CharVars",
              CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
            { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "HeroLevel" } },
            { Function = BBSetVarInTable, Params = { DestVar = "Wait", SrcValue = 18 } },
            { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 7, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Wait", SrcValue = 13 } },
            } },
            { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 12, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Wait", SrcValue = 8 } },
            } },
            { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Wait", Src2Value = 0, DestVar = "ViPassiveReady",
                DestVarTable = "CharVars", MathOp = MO_ADD } },
            { Function = BBSetPassiveCooldown312, Params = { OwnerVar = "Owner", Duration = 0, DurationVar = "Wait" } },
            { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth,
                PARType = PAR_MANA } },
            { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Value = 0.1, DestVar = "Shield",
                DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViPassiveBuff",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
          { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "ViR", LevelVar = "Rank",
              LevelVarTable = "InstanceVars" } },
          { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "ViR" } },
          { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
          { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
              DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
          { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
              MathOp = MO_ADD } },
          { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Value = 0.75, DestVar = "Damage", MathOp = MO_MULTIPLY } },
          { Function = BBGetOffsetAngle, Params = { UnitVar = "Owner", OffsetPointVar = "Unit", OutputAngleVar = "Side" } },
          { Function = BBIf, Params = { Src1Var = "Side", Value2 = 0, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Turn", SrcValue = 100 } },
          } },
          { Function = BBElse, Params = {}, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Turn", SrcValue = -100 } },
          } },
          { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 25000, OffsetAngle = 0,
              OffsetAngleVar = "Turn", PositionVar = "Edge" } },
          { Function = BBGetOffsetAngle, Params = { UnitVar = "Unit", OffsetPointVar = "Edge", OutputAngleVar = "Away" } },
          { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Unit", Distance = 350, OffsetAngle = 0, OffsetAngleVar = "Away",
              PositionVar = "Push" } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "ViRKnockback" }, SubBlocks = {
            { Function = BBMove, Params = { UnitVar = "Unit", TargetVar = "Push", Speed = 840, Gravity = 10, MoveBackBy = 0,
                MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
                IdealDistance = 350 } },
          } },
          { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
              DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
              SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        } },
      } },
    } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Prey", PointVar = "FromHere", DestVar = "Distance" } },
    { Function = BBIf, Params = { Src1Var = "Distance", Value2 = 165, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rank", DestVarTable = "NextBuffVars", SrcVar = "Rank",
          SrcVarTable = "InstanceVars" } },
      { Function = BBSetVarInTable, Params = { DestVar = "Done", DestVarTable = "InstanceVars", SrcValue = 1 } },
      -- The run's animation stops before the blow's one starts (3.11 to 3.13 replays): stopped after it, Vi threw no punch.
      { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViRDunkTargetSelf",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
    { Function = BBElseIf, Params = { Src1Var = "Now", Src2Var = "Next", Src2VarTable = "InstanceVars",
        CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
     { Function = BBIf, Params = { Src1Var = "ViPass", Src1VarTable = "CharVars", Src2Var = "LastPass", Src2VarTable = "InstanceVars",
        CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "LastPass", DestVarTable = "InstanceVars", SrcVar = "ViPass", SrcVarTable = "CharVars" } },
      { Function = BBMath, Params = { Src1Var = "ViPass", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "FirstPass",
          Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Runs", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
      -- The run's trail, once at each of her passes, 100 ahead of her (80 of 80 in the 3.11 to 3.13 replays, 0.25 to 0.27 s apart).
      { Function = BBIf, Params = { Src1Var = "Runs", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "ViRTrailAt", DestVarTable = "CharVars", SrcVar = "Now" } },
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 100, OffsetAngle = 0, PositionVar = "Trail" } },
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_ChargedRun_impact.troy", BindObjectVar = "Nothing", PosVar = "Trail",
            BoneName = "BUFFBONE_GLB_CHANNEL_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
            SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
            FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 800 } },
      { Function = BBIf, Params = { Src1Var = "Runs", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 921 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Runs", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1050 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Runs", Src1VarTable = "InstanceVars", Value2 = 3, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1188 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Runs", Src1VarTable = "InstanceVars", Value2 = 4, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Speed", SrcValue = 1333 } },
      } },
      { Function = BBMoveToUnit, Params = { UnitVar = "Owner", TargetVar = "Prey", Speed = 0, SpeedVar = "Speed", Gravity = 0,
          MoveBackBy = 0, MaxTrackDistance = 1500, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER } },
     } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBIf, Params = { Src1Var = "Done", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = true } },
  } },
  -- Neon Strike Vi: her glasses again, which the ultimate took away (3.11 and 3.12 replays; what puts them down is not proven).
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "GlassesOff_Loop", ScaleTime = 0, TargetVar = "Owner", Loop = true, Blend = false, Lock = false } },
  } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx3", EffectIDVarTable = "InstanceVars" } },
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Sight1", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBRemovePerceptionBubble, Params = { BubbleIDVar = "Sight2", BubbleIDVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Done", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBStopMove, Params = { TargetVar = "Owner" } },
  } },
}

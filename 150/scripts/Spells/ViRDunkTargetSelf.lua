-- NOT RETAIL: written for Amberline (150/scripts/README.md). Assault and Battery's blow, for 1 s: the target is thrown up for 1.25 s at
-- once; Vi goes 261 past it at 276 without turning; the damage falls 0.73 s after she reached it, with Vi_R_DunkTarget_tar (Riot, 51
-- blows).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Rank", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "ViRTarget", SrcVarTable = "CharVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Start", SecondsVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Struck", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Lifted", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSetVarInTable, Params = { DestVar = "Dropped", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "TeamID", Radius = 50, TargetVar = "Prey", Duration = 1,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = true, BubbleIDVar = "Sight312" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Prey", PositionVar = "PreyPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "PreyPos" } },
  { Function = BBBreakSpellShields, Params = { TargetVar = "Prey" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "ViRDunkStun",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1,
      Duration = 1.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell4_hit", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
      Lock = true } },
  -- Riot leaves one at the blow at most: none here when the run's trail has only just left one.
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "ViRTrailAt", Src2VarTable = "CharVars", Src2Value = 0,
      DestVar = "Since", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Since", Value2 = 0.12, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_ChargedRun_impact.troy", BindObjectVar = "Nothing", PosVar = "PreyPos",
          BoneName = "BUFFBONE_GLB_CHANNEL_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
          SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
          FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Racer_R_Pillar.troy", BindObjectVar = "Nothing", PosVar = "PreyPos",
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_Pillar.troy", BindObjectVar = "Nothing", PosVar = "PreyPos",
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2000, OffsetAngle = 0, PositionVar = "Beyond" } },
  { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "Beyond", EndPosVar = "Beyond",
      OverrideCastPosition = true, OverrideCastPosVar = "Owner", SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Rank",
      OverrideForceLevelVarTable = "InstanceVars", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
      ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViRVoice",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 261, OffsetAngle = 0, PositionVar = "Past" } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "Past", Speed = 276, Gravity = 0, MoveBackBy = 0,
      MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER, MovementOrdersFacing = KEEP_CURRENT_FACING,
      IdealDistance = 0 } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetCanMove } },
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
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "ViRTarget", SrcVarTable = "CharVars" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Start", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Age", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Lifted", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.05, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Lifted", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "ViRKnockup",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1,
            Duration = 0.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Dropped", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.5, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Dropped", DestVarTable = "InstanceVars", SrcValue = 1 } },
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Prey", AttackerVar = "Owner", BuffName = "ViRKnockdown",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1,
            Duration = 0.25, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Struck", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Age", Value2 = 0.71, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Struck", DestVarTable = "InstanceVars", SrcValue = 1 } },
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
          { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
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
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_R_DunkTarget_tar.troy", BindObjectVar = "Prey",
            TargetObjectVar = "Prey", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
            FollowsGroundTilt = false, FacesTarget = false } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Prey", Damage = 0,
            DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1,
            SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanAttack } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetCanMove } },
  { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = false } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). Tidecaller's Blessing (E), 3.12.0.258: for Effect5 seconds the next Effect4
-- basic attacks of an allied champion deal Effect1 (+ Coefficient x Nami's ability power) magic damage and slow by Effect2 percent for
-- Effect3 seconds. The counter over the ally goes down as an attack is launched, the effect comes when it lands (Riot). Attacks on
-- structures count but add nothing (not proven). With the skin Koi Nami the effect has its own name, preloaded by the client's stub of this
-- spell (never seen in a replay: it takes the place of the plain one, as with Riot's other skins).
-- An instant cast draws nothing by itself: Riot turns her to the ally and plays Spell3 (252 casts of 252, four 3.12 replays and one of 3.11).
TargetExecuteBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
  { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
  { Function = BBPlayAnimation, Params = { AnimationName = "Spell3", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Bonus", Effect = 1, SpellName = "NamiE", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "NamiE" } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Bonus",
      MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "Bonus", DestVarTable = "NextBuffVars", SrcVar = "Bonus" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "SlowPercent", DestVarTable = "NextBuffVars", Effect = 2, SpellName = "NamiE",
      LevelVar = "Level" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "SlowTime", DestVarTable = "NextBuffVars", Effect = 3, SpellName = "NamiE",
      LevelVar = "Level" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Launches", DestVarTable = "NextBuffVars", Effect = 4, SpellName = "NamiE",
      LevelVar = "Level" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 5, SpellName = "NamiE", LevelVar = "Level" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_Koi_E_cas.troy", BindObjectVar = "Target", TargetObjectVar = "Nothing",
        Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_E_cas.troy", BindObjectVar = "Target", TargetObjectVar = "Nothing",
        Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
  } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiE",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiPassiveDebuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1, Duration = 1.5,
      BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Bonus", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "SlowPercent", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "SlowTime", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Launches", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Hits", DestVarTable = "InstanceVars", SrcVar = "Launches",
      SrcVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_E_Counter3.troy", BindObjectVar = "Owner",
      BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Count",
      EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
      FollowsGroundTilt = false, FacesTarget = false } },
}
-- Attacks on wards do not use a charge (patch notes, V3.03).
BuffOnLaunchAttackBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Launches", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Launches", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1,
          DestVar = "Launches", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBIf, Params = { Src1Var = "AttackMissile", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
        { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
        { Function = BBMissileEffect312, Params = { EffectName = "Nami_E_mis_ally.troy", MissileIDVar = "AttackMissile", BoneName = "Root",
            PosVar = "Here", OnTarget = false } },
      } },
      { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Count", EffectIDVarTable = "InstanceVars" } },
      { Function = BBIf, Params = { Src1Var = "Launches", Src1VarTable = "InstanceVars", Value2 = 2, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_E_Counter2.troy", BindObjectVar = "Owner",
            BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Count",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "Launches", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_E_Counter1.troy", BindObjectVar = "Owner",
            BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Count",
            EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
            FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false,
            FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "Hits", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 1, DestVar = "Hits",
        DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "Target", Src2Var = "Owner", CompareOp = CO_DIFFERENT_TEAM }, SubBlocks = {
            { Function = BBSetBuffCasterUnit, Params = { CasterVar = "Nami" } },
            { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
            { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "HitPos" } },
            { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_E_tar.troy", BindObjectVar = "Nothing", PosVar = "HitPos",
                TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
            { Function = BBMath, Params = { Src1Var = "SlowPercent", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = -0.01,
                DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Nami", BuffName = "NamiESlow",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
                Duration = 0, DurationVar = "SlowTime", DurationVarTable = "InstanceVars", BuffVarsTable = "NextBuffVars", TickRate = 0,
                CanMitigateDuration = true, IsHiddenOnClient = false } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Nami", CallForHelpAttackerVar = "Nami", TargetVar = "Target", Damage = 0,
                DamageVar = "Bonus", DamageVarTable = "InstanceVars", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC,
                PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
                IgnoreDamageCrit = false } },
          } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Hits", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Count", EffectIDVarTable = "InstanceVars" } },
}

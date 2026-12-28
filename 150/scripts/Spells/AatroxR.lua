-- NOT RETAIL: written for Amberline (150/scripts/README.md). Massacre (R), 3.12.0.258: 0.25 s after the cast the enemy champions within
-- CastRadius (550) take Effect2 (+ Coefficient x ability power) and AatroxRHeal flies from each to him, for show; then for Effect1 s
-- Effect3 percent of attack speed, 175 of attack range (tooltip) and his other blade and clips (Riot).
SelfExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_R_Activate.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Reach", DataField = "CastRadius", SpellName = "AatroxR" } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 0, RangeVar = "Reach",
      Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 2, SpellName = "AatroxR", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "AatroxR" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_R_active_hit_tar.troy", BindObjectVar = "Unit",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Unit", PositionVar = "There" } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Owner", PosVar = "Owner", EndPosVar = "Owner",
        OverrideCastPosition = true, OverrideCastPosVar = "There", SlotNumber = 5, SlotType = ExtraSlots, OverrideForceLevel = 0,
        OverrideForceLevelVar = "Level", OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
        ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
  } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Time", Effect = 1, SpellName = "AatroxR", LevelVar = "Level" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxR",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0, DurationVar = "Time", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
      IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Slot1 = 3, Slot2 = 10, CritSlot = 14 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", DestVarTable = "InstanceVars", SpellSlotValue = 3,
      SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_R_Aura_Self.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "WLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "WLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Red", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Rage", SrcValue = 0 } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWPower" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Red", SrcValue = 1 } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxR" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rage", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponLife.troy", BindObjectVar = "Owner", BoneName = "WEAPON",
            TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponLifeR.troy", BindObjectVar = "Owner",
            BoneName = "WEAPON", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponPower.troy", BindObjectVar = "Owner",
            BoneName = "WEAPON", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponPowerR.troy", BindObjectVar = "Owner",
            BoneName = "WEAPON", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWParticle", ResetDuration = 0 } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OverrideAnim = "Idle_Ult", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OverrideAnim = "Spell2_Ult", OwnerVar = "Owner" } },
  { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Run", OverrideAnim = "Run_Ult", OwnerVar = "Owner" } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBGetSpellEffect, Params = { DestVar = "Haste", Effect = 3, SpellName = "AatroxR", LevelVar = "Level",
      LevelVarTable = "InstanceVars" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 2, ValueVar = "Haste" } },
  { Function = BBMath, Params = { Src1Var = "Haste", Src1Value = 0, Src2Value = 0.01, DestVar = "Haste", MathOp = MO_MULTIPLY } },
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Haste" } },
  { Function = BBIncStat, Params = { Stat = IncFlatAttackRangeMod, TargetVar = "Owner", Delta = 175 } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetAttackSlots150, Params = { TargetVar = "Owner", Clear = true } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "WLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "WLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Red", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Rage", SrcValue = 0 } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWPower" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Red", SrcValue = 1 } },
    } },
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxR" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rage", SrcValue = 1 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponLife.troy", BindObjectVar = "Owner", BoneName = "WEAPON",
            TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponLifeR.troy", BindObjectVar = "Owner",
            BoneName = "WEAPON", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponPower.troy", BindObjectVar = "Owner",
            BoneName = "WEAPON", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Red", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Rage", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_WeaponPowerR.troy", BindObjectVar = "Owner",
            BoneName = "WEAPON", TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "AatroxBlade", EffectIDVarTable = "CharVars",
            SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
            FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false,
            FacesTarget = false } },
      } },
    } },
  } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Idle1", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OwnerVar = "Owner" } },
  { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Run", OwnerVar = "Owner" } },
  { Function = BBSetVarInTable, Params = { DestVar = "RunStep", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Spell4End", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = true,
        Lock = false, Riot312Bit16 = true } },
  } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWLife" }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWParticle",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  } },
}

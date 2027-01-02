-- NOT RETAIL: written for Amberline (150/scripts/README.md). Excessive Force (E), 3.12.0.258: Vi's next attack within 6 s is ViEAttack. A
-- cast uses a charge (see CharScriptVi); the 1 s of cooldown runs from the end of the buff (Riot: the slot goes to 0 at the cast and to 1
-- when the buff goes).
CanCastBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = false } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIf, Params = { Src1Var = "ELevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "ViEAmmo", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
      { Function = BBSetReturnValue, Params = { SrcValue = true } },
    } },
  } },
}
-- Riot (seven games of 3.11 to 3.13, 664 casts): each cast draws one of the two clips of the attack, Spell2 or Spell2_A, as often one as the other;
-- the choice holds 6 s (ViRunCycleManager clears it). Neon Strike Vi (skin 1) shakes her gloves (268 of 268).
-- Heads or tails: the side of a random point around her.
SelfExecuteBuildingBlocks = {
  { Function = BBGetRandomPointInAreaUnit, Params = { TargetVar = "Owner", Radius = 200, InnerRadius = 100, ResultVar = "Toss" } },
  { Function = BBGetOffsetAngle, Params = { UnitVar = "Owner", OffsetPointVar = "Toss", OutputAngleVar = "TossSide" } },
  { Function = BBIf, Params = { Src1Var = "TossSide", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OverrideAnim = "Spell2_A", OwnerVar = "Owner" } },
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 6, DestVar = "OtherPunch", DestVarTable = "CharVars", MathOp = MO_ADD } },
  } },
  { Function = BBElseIf, Params = { Src1Var = "OtherPunch", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Spell2", OwnerVar = "Owner" } },
    { Function = BBSetVarInTable, Params = { DestVar = "OtherPunch", DestVarTable = "CharVars", SrcValue = 0 } },
  } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBPlayAnimation, Params = { AnimationName = "Shake_Gloves", ScaleTime = 0, TargetVar = "Owner", Loop = false, Blend = false, Lock = false } },
  } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 2, Src = 0, BroadcastEvent = false } },
  { Function = BBSetVarInTable, Params = { DestVar = "WasFull", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "ViEAmmo", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "WasFull", SrcValue = 1 } },
  } },
  { Function = BBMath, Params = { Src1Var = "ViEAmmo", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1, DestVar = "ViEAmmo",
      DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
  { Function = BBIf, Params = { Src1Var = "WasFull", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Recharge", DataField = "AmmoRechargeTime", SpellName = "ViE",
        DataFieldByLevel = true, LevelVar = "ELevel" } },
    { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
    { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Recharge", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Recharge",
        MathOp = MO_MULTIPLY } },
    { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
    { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "Recharge", Src2Value = 0, DestVar = "ViENext",
        DestVarTable = "CharVars", MathOp = MO_ADD } },
  } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Recharge", DataField = "AmmoRechargeTime", SpellName = "ViE",
      DataFieldByLevel = true, LevelVar = "ELevel" } },
  { Function = BBGetStat, Params = { Stat = GetPercentCooldownMod, TargetVar = "Owner", DestVar = "CooldownStat" } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "CooldownStat", Src2Value = 0, DestVar = "CooldownMult", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Recharge", Src1Value = 0, Src2Var = "CooldownMult", Src2Value = 0, DestVar = "Recharge",
      MathOp = MO_MULTIPLY } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "ViENext", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
      DestVar = "Left", MathOp = MO_SUBTRACT } },
  { Function = BBSetSpellAmmo312, Params = { OwnerVar = "Owner", SlotNumber = 2, Ammo = 0, AmmoVar = "ViEAmmo", AmmoVarTable = "CharVars",
      Remaining = 0, RemainingVar = "Left", Total = 0, TotalVar = "Recharge" } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViE",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 6, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
-- 3.11 to 3.13 replays: 50 more attack range while the attack is armed (268 of 268 changes).
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncFlatAttackRangeMod, TargetVar = "Owner", Delta = 50 } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSealSpellSlot, Params = { State = true, SlotType = SpellSlots, SpellSlot = 2, TargetVar = "Owner",
      SpellbookType = SPELLBOOK_CHAMPION } },
  -- 3.11 to 3.13 replays (247 of 296 casts between a hit and the next attack): the attack that is still
  -- playing is told to stop at the cast (flags 0x03), as one still in its windup is.
  { Function = BBCancelAutoAttack, Params = { TargetVar = "Owner", Reset = true, StopSwing = true } },
  { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 5, CancelAttack = false,
      AutoAttackSpellLevel = 1 } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_E_activate_hands_L.troy", BindObjectVar = "Owner",
      BoneName = "L_GloveForarm", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_E_activate_hands_R.troy", BindObjectVar = "Owner",
      BoneName = "R_GloveForarm", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars",
      SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSealSpellSlot, Params = { State = false, SlotType = SpellSlots, SpellSlot = 2, TargetVar = "Owner",
      SpellbookType = SPELLBOOK_CHAMPION } },
  -- 3.11 to 3.13 replays: the punch itself is stopped as the buff goes, 621 of 621 hits (flags 0x03).
  { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false, StopSwing = true } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx1", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION, SlotType = SpellSlots,
      SlotNumber = 2, Src = 1, BroadcastEvent = false } },
  -- Neon Strike Vi (skin 1), 3.11 and 3.13 replays: the gloves' clip is stopped when the buff goes, by its name in 3.13 (81 of 81).
  -- No 3.12 replay has that skin.
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBStopCurrentOverrideAnimation, Params = { TargetVar = "Owner", AnimationName = "Shake_Gloves", Blend = true } },
  } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
  } },
  { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Main", SrcVar = "Target" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "ELevel", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
    { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "TotalAD", Src2Value = 0, DestVar = "Crit",
        MathOp = MO_DIVIDE } },
    { Function = BBMath, Params = { Src1Var = "Crit", Src1Value = 0, Src2Value = 1, DestVar = "Crit", MathOp = MO_MAX } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Punch", Effect = 1, SpellName = "ViE", LevelVar = "ELevel" } },
    { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Value = 1.15, DestVar = "ADPart", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Punch", Src1Value = 0, Src2Var = "ADPart", Src2Value = 0, DestVar = "Punch",
        MathOp = MO_ADD } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 1, SpellName = "ViE" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "AP" } },
    { Function = BBMath, Params = { Src1Var = "AP", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, DestVar = "APPart",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Punch", Src1Value = 0, Src2Var = "APPart", Src2Value = 0, DestVar = "Punch",
        MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Punch", Src1Value = 0, Src2Var = "Crit", Src2Value = 0, DestVar = "DamageAmount",
        MathOp = MO_MULTIPLY } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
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
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      } },
    } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_E_tar.troy", BindObjectVar = "Target", TargetObjectVar = "Target",
          Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
          FacesTarget = false } },
    } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_E_Minion_tar.troy", BindObjectVar = "Target",
          TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
    } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "TargetPos" } },
    { Function = BBFaceDirection, Params = { TargetVar = "Owner", LocationVar = "TargetPos" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2000, OffsetAngle = 0, PositionVar = "Behind" } },
    { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "From" } },
    { Function = BBGetOffsetAngle, Params = { UnitVar = "Target", OffsetPointVar = "Behind", OutputAngleVar = "Turn" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Target", Distance = 800, OffsetAngle = 0, OffsetAngleVar = "Turn",
        PositionVar = "ShockEnd" } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "ShockEnd", EndPosVar = "ShockEnd",
        OverrideCastPosition = true, OverrideCastPosVar = "From", SlotNumber = 6, SlotType = ExtraSlots, OverrideForceLevel = 1,
        OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
        UpdateAutoAttackTimer = false } },
    { Function = BBGetSpellEffect, Params = { DestVar = "ConeLength", DataField = "CastConeDistance", SpellName = "ViEArea" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "ConeAngle", DataField = "CastConeAngle", SpellName = "ViEArea" } },
    -- 3.11 to 3.13 replays (12 games, 932 units hit beside the target): every unit within 200 of the target, whatever the side, and the units
    -- in a cone that starts at the target and opens away from Vi, ViEArea's 600 long and 35 degrees each side, widened by half the unit's width
    -- (none more than 592 from the target, up to 843 from Vi). The 200 is measured, no record carries it.
    { Function = BBForEachUnitBehind312, Params = { AttackerVar = "Owner", CenterVar = "Main", FacingVar = "Behind", Radius = 200, Range = 0,
        RangeVar = "ConeLength", Angle = 0, AngleVar = "ConeAngle", Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ",
        IteratorVar = "Unit" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Main", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
            DamageVar = "Punch", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
            SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_E_tar.troy", BindObjectVar = "Unit", TargetObjectVar = "Unit",
              Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
              FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
              FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_E_Minion_tar.troy", BindObjectVar = "Unit",
              TargetObjectVar = "Unit", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
      } },
    } },
  } },
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). Harrier: Valor marks an enemy (QuinnW, QuinnW_Cosmetic, 4.5 s) and her next
-- attack on it is QuinnWEnhanced: 25 at level 1, 10 more a level to 14 and 15 more a level from there, + 50 percent of her bonus attack
-- damage in the attack's own damage (wiki, October 2013; RiotZed, 4.17 replays). Not while she is Valor. When: the replays (3.11 and 3.12,
-- 420 marks) have the shortest gaps from mark to mark at 7.0 s at level 1, 5.7 at 5, 4.7 from 8 and 3.9 at 18, whether the mark was used or
-- not, so max(3.9, 6.6 - level / 4) here. The wiki of the time says 10 s, or 3 after a used mark: the replays do not show that. On whom:
-- the unit she last attacked, else the nearest champion within 800, else the nearest unit within 650 (Riot marked units up to 666 away);
-- the exact rule is not known (wiki: low health units first).
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Over", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "QuinnUnlock", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "QuinnUnlock", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
        DestVar = "QuinnUnlock", DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
    { Function = BBIf, Params = { Src1Var = "QuinnUnlock", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "QuinnRtimeout" }, SubBlocks = {
        { Function = BBUnlockAnimation, Params = { OwnerVar = "Owner", Blend = false } },
      } },
    } },
  } },
  { Function = BBGetLevel, Params = { TargetVar = "Owner", DestVar = "HeroLevel" } },
  { Function = BBMath, Params = { Src1Var = "HeroLevel", Src1Value = 0, Src2Value = 10, DestVar = "Base", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Base", Src1Value = 0, Src2Value = 15, DestVar = "Base", MathOp = MO_ADD } },
  { Function = BBIf, Params = { Src1Var = "HeroLevel", Value2 = 14, CompareOp = CO_GREATER_THAN }, SubBlocks = {
    { Function = BBMath, Params = { Src1Var = "HeroLevel", Src1Value = 0, Src2Value = 15, DestVar = "Base", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Base", Src1Value = 0, Src2Value = 55, DestVar = "Base", MathOp = MO_SUBTRACT } },
  } },
  { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "BonusAD" } },
  { Function = BBMath, Params = { Src1Var = "BonusAD", Src1Value = 0, Src2Value = 0.5, DestVar = "Extra", MathOp = MO_MULTIPLY } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 1, ValueVar = "Extra" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 0, Index = 2, ValueVar = "Base" } },
  { Function = BBSetBuffToolTipVar, Params = { Value = 4.5, Index = 3 } },
  { Function = BBMath, Params = { Src1Var = "Base", Src1Value = 0, Src2Var = "Extra", Src2Value = 0, DestVar = "QuinnAdd",
      DestVarTable = "CharVars", MathOp = MO_ADD } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "QuinnRtimeout" }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "QuinnMarkNow", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "QuinnMarkNow", DestVarTable = "CharVars", SrcValue = 0 } },
        { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "QuinnVaulted", SrcVarTable = "CharVars" } },
        { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "QuinnPrey", DestVarTable = "CharVars", SrcVar = "Prey" } },
          { Function = BBGetGameTime, Params = { SecondsVar = "QuinnMarkAt", SecondsVarTable = "CharVars" } },
          { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar.troy", BindObjectVar = "Prey",
              BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
              FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = true } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar_enemy_sound.troy", BindObjectVar = "Prey",
              TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
          { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Side" } },
          { Function = BBModifyPosition, Params = { PositionVar = "Side", x = 150, y = 0, z = 0 } },
          { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "Side", EndPosVar = "Side",
              OverrideCastPosition = true, OverrideCastPosVar = "Owner", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true,
              FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
        } },
      } },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "HeroLevel", Src1Value = 0, Src2Value = -0.25, DestVar = "Wait", MathOp = MO_MULTIPLY } },
        { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Value = 6.6, DestVar = "Wait", MathOp = MO_ADD } },
        { Function = BBMath, Params = { Src1Var = "Wait", Src1Value = 0, Src2Value = 3.9, DestVar = "Wait", MathOp = MO_MAX } },
        { Function = BBMath, Params = { Src1Var = "QuinnMarkAt", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Wait", Src2Value = 0,
            DestVar = "Next", MathOp = MO_ADD } },
        { Function = BBIf, Params = { Src1Var = "Now", Src2Var = "Next", CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 0 } },
          { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "QuinnHitAt", Src2VarTable = "CharVars", Src2Value = 0,
              DestVar = "Rest", MathOp = MO_SUBTRACT } },
          { Function = BBIf, Params = { Src1Var = "Rest", Value2 = 3, CompareOp = CO_LESS_THAN }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Prey", SrcVar = "QuinnHitOn", SrcVarTable = "CharVars" } },
            { Function = BBIf, Params = { Src1Var = "Prey", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
              { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "FromHere" } },
              { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Prey", PointVar = "FromHere", DestVar = "Gap" } },
              { Function = BBIf, Params = { Src1Var = "Gap", Value2 = 800, CompareOp = CO_LESS_THAN_OR_EQUAL }, SubBlocks = {
                { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
                { Function = BBSetVarInTable, Params = { DestVar = "QuinnPrey", DestVarTable = "CharVars", SrcVar = "Prey" } },
                { Function = BBGetGameTime, Params = { SecondsVar = "QuinnMarkAt", SecondsVarTable = "CharVars" } },
                { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
                { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar.troy", BindObjectVar = "Prey",
                    BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                    SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
                    FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = true } },
                { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar_enemy_sound.troy", BindObjectVar = "Prey",
                    TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                    UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                    SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
                { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Side" } },
                { Function = BBModifyPosition, Params = { PositionVar = "Side", x = 150, y = 0, z = 0 } },
                { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "Side", EndPosVar = "Side",
                    OverrideCastPosition = true, OverrideCastPosVar = "Owner", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 1,
                    OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
                    UpdateAutoAttackTimer = false } },
              } },
            } },
          } },
          { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 800,
                Flags = "AffectEnemies AffectHeroes ", IteratorVar = "Unit", MaximumUnitsToPick = 1, InclusiveBuffFilter = true }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Found", SrcValue = 1 } },
              { Function = BBSetVarInTable, Params = { DestVar = "QuinnPrey", DestVarTable = "CharVars", SrcVar = "Unit" } },
              { Function = BBGetGameTime, Params = { SecondsVar = "QuinnMarkAt", SecondsVarTable = "CharVars" } },
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar.troy", BindObjectVar = "Unit",
                  BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                  SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
                  FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = true } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar_enemy_sound.troy", BindObjectVar = "Unit",
                  TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Side" } },
              { Function = BBModifyPosition, Params = { PositionVar = "Side", x = 150, y = 0, z = 0 } },
              { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "Side", EndPosVar = "Side",
                  OverrideCastPosition = true, OverrideCastPosVar = "Owner", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 1,
                  OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
                  UpdateAutoAttackTimer = false } },
            } },
          } },
          { Function = BBIf, Params = { Src1Var = "Found", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBForNClosestVisibleUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 650,
                Flags = "AffectEnemies AffectNeutral AffectMinions ", IteratorVar = "Unit", MaximumUnitsToPick = 1,
                InclusiveBuffFilter = true }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "QuinnPrey", DestVarTable = "CharVars", SrcVar = "Unit" } },
              { Function = BBGetGameTime, Params = { SecondsVar = "QuinnMarkAt", SecondsVarTable = "CharVars" } },
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar.troy", BindObjectVar = "Unit",
                  BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                  SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
                  FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = false, FollowsGroundTilt = false, FacesTarget = true } },
              { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_tar_enemy_sound.troy", BindObjectVar = "Unit",
                  TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                  UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Side" } },
              { Function = BBModifyPosition, Params = { PositionVar = "Side", x = 150, y = 0, z = 0 } },
              { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "Side", EndPosVar = "Side",
                  OverrideCastPosition = true, OverrideCastPosVar = "Owner", SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 1,
                  OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
                  UpdateAutoAttackTimer = false } },
            } },
          } },
        } },
      } },
    } },
  } },
}
BuffOnPreAttackBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Marked", SrcValue = 0 } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Owner", BuffName = "QuinnW" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "QuinnRtimeout" }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Marked", SrcValue = 1 } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Marked", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Over", Src1VarTable = "InstanceVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Over", DestVarTable = "InstanceVars", SrcValue = 1 } },
      { Function = BBOverrideAutoAttack, Params = { OwnerVar = "Owner", SlotType = ExtraSlots, SpellSlot = 1, CancelAttack = false,
          AutoAttackSpellLevel = 1 } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Over", Src1VarTable = "InstanceVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Over", DestVarTable = "InstanceVars", SrcValue = 0 } },
      { Function = BBRemoveOverrideAutoAttack, Params = { OwnerVar = "Owner", CancelAttack = false } },
    } },
  } },
}
BuffOnLaunchAttackBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Owner", BuffName = "QuinnW" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "QuinnRtimeout" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "QuinnW", ResetDuration = 0 } },
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBIf, Params = { Src1Var = "Level", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "QuinnPassiveAmmo",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
            Duration = 3, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_cas_passive.troy", BindObjectVar = "Owner",
            BoneName = "Weapon_Top", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
            SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
            FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
    } },
  } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Owner", BuffName = "QuinnW_Cosmetic" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "QuinnW" }, SubBlocks = {
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "QuinnW_Cosmetic",
          ResetDuration = 0 } },
      { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
      { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
      } },
      { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
      } },
      { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "QuinnAdd", Src2VarTable = "CharVars",
            Src2Value = 0, DestVar = "DamageAmount", MathOp = MO_ADD } },
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_Enhanced.troy", BindObjectVar = "Target",
              BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
              FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Quinn_W_Enhanced_minion.troy", BindObjectVar = "Target",
              BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
              FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
      } },
    } },
  } },
  -- A turret is never marked (0 of 346 marks, 117 attacks on structures).
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBGetGameTime, Params = { SecondsVar = "QuinnHitAt", SecondsVarTable = "CharVars" } },
      { Function = BBSetVarInTable, Params = { DestVar = "QuinnHitOn", DestVarTable = "CharVars", SrcVar = "Target" } },
    } },
  } },
}
BuffOnDealDamageBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "QuinnFought", SecondsVarTable = "CharVars" } },
}
BuffOnTakeDamageBuildingBlocks = {
  { Function = BBGetGameTime, Params = { SecondsVar = "QuinnFought", SecondsVarTable = "CharVars" } },
}

-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vault Breaker's dash, through walls (RiotZed, 4.17 replays: 295 dashes, all
-- straight, 80 across walls). ViQMissile strikes what is on the way; when she stops, whatever is still within 175 of her is struck too
-- (wiki: 725 of dash and 900 of reach; Riot: the last hits fall in the frame of the stop, up to 187 ahead of her).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "EndPos", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Speed", RequiredVarTable = "InstanceVars" } },
  { Function = BBRequireVar, Params = { RequiredVar = "Reach", RequiredVarTable = "InstanceVars" } },
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = true, Status = SetGhosted } },
  { Function = BBMove, Params = { UnitVar = "Owner", TargetVar = "EndPos", TargetVarTable = "InstanceVars", Speed = 0, SpeedVar = "Speed",
      SpeedVarTable = "InstanceVars", Gravity = 0, MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
      MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0, IdealDistanceVar = "Reach",
      IdealDistanceVarTable = "InstanceVars" } },
}
BuffOnMoveEndBuildingBlocks = {
  { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSetStatus, Params = { TargetVar = "Owner", SrcValue = false, Status = SetGhosted } },
  { Function = BBStopMove, Params = { TargetVar = "Owner" } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQ", ResetDuration = 0 } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Owner", Range = 175,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBIfNotHasBuff, Params = { OwnerVar = "Unit", CasterVar = "Owner", BuffName = "ViQMarker" }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViQMarker",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
            Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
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
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "WLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
        { Function = BBIf, Params = { Src1Var = "WLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
              { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Dents", TargetVar = "Unit", CasterVar = "Owner",
                  BuffName = "ViWProc" } },
              { Function = BBIf, Params = { Src1Var = "Dents", Value2 = 2, CompareOp = CO_LESS_THAN }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViWProc",
                    BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 3,
                    NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                    IsHiddenOnClient = false } },
              } },
              { Function = BBElse, Params = {}, SubBlocks = {
                { Function = BBSpellBuffClear, Params = { TargetVar = "Unit", BuffName = "ViWProc" } },
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViWBuff",
                    BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                    NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                    IsHiddenOnClient = false } },
                { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
                  { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViWShred",
                      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
                      NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                      IsHiddenOnClient = false } },
                } },
                { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
                  { Function = BBSetVarInTable, Params = { DestVar = "Epic", SrcValue = 0 } },
                  { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Who" } },
                  { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Dragon", CompareOp = CO_EQUAL }, SubBlocks = {
                    { Function = BBSetVarInTable, Params = { DestVar = "Epic", SrcValue = 1 } },
                  } },
                  { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Worm", CompareOp = CO_EQUAL }, SubBlocks = {
                    { Function = BBSetVarInTable, Params = { DestVar = "Epic", SrcValue = 1 } },
                  } },
                  { Function = BBIf, Params = { Src1Var = "Epic", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
                    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViWShredEpic",
                        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                        Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
                  } },
                  { Function = BBElse, Params = {}, SubBlocks = {
                    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViWShred",
                        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1,
                        NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                        IsHiddenOnClient = false } },
                  } },
                } },
                { Function = BBGetSpellEffect, Params = { DestVar = "Percent", Effect = 1, SpellName = "ViW", LevelVar = "WLevel" } },
                { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "BonusAD" } },
                { Function = BBMath, Params = { Src1Var = "BonusAD", Src1Value = 0, Src2Value = 0.02857, DestVar = "Extra",
                    MathOp = MO_MULTIPLY } },
                { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Var = "Extra", Src2Value = 0, DestVar = "Percent",
                    MathOp = MO_ADD } },
                { Function = BBMath, Params = { Src1Var = "Percent", Src1Value = 0, Src2Value = 0.01, DestVar = "Percent",
                    MathOp = MO_MULTIPLY } },
                { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Unit", Function = GetMaxHealth,
                    PARType = PAR_MANA } },
                { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Var = "Percent", Src2Value = 0,
                    DestVar = "DentDamage", MathOp = MO_MULTIPLY } },
                { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
                  { Function = BBMath, Params = { Src1Var = "DentDamage", Src1Value = 0, Src2Value = 300, DestVar = "DentDamage",
                      MathOp = MO_MIN } },
                } },
                { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit",
                    Damage = 0, DamageVar = "DentDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC,
                    PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
                    IgnoreDamageCrit = false } },
              } },
            } },
          } },
        } },
        { Function = BBSetVarInTable, Params = { DestVar = "Hit", SrcVar = "ViQDamage", SrcVarTable = "CharVars" } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBMath, Params = { Src1Var = "Hit", Src1Value = 0, Src2Value = 0.75, DestVar = "Hit", MathOp = MO_MULTIPLY } },
        } },
        { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_tar.troy", BindObjectVar = "Unit", BoneName = "Spine",
              TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_Minion_tar.troy", BindObjectVar = "Unit", BoneName = "Spine",
              TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
            DamageVar = "Hit", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
            SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        -- Minions and monsters are thrown to where she is, in half a second (3.11 to 3.13 replays: 548 of 556 that lived).
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Pulled", SrcValue = 1 } },
          { Function = BBGetUnitSkinName, Params = { TargetVar = "Unit", DestVar = "Who" } },
          { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Dragon", CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Pulled", SrcValue = 0 } },
          } },
          { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Worm", CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Pulled", SrcValue = 0 } },
          } },
          { Function = BBIf, Params = { Src1Var = "Who", Value2 = "TT_Spiderboss", CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Pulled", SrcValue = 0 } },
          } },
          { Function = BBIf, Params = { Src1Var = "Pulled", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 0, OffsetAngle = 0, PositionVar = "Pull" } },
            { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Unit", PointVar = "Pull", DestVar = "PullLength" } },
            { Function = BBMath, Params = { Src1Var = "PullLength", Src1Value = 0, Src2Value = 0.5, DestVar = "PullSpeed", MathOp = MO_DIVIDE } },
            { Function = BBMath, Params = { Src1Var = "PullSpeed", Src1Value = 0, Src2Value = 1, DestVar = "PullSpeed", MathOp = MO_MAX } },
            { Function = BBMove, Params = { UnitVar = "Unit", TargetVar = "Pull", Speed = 0, SpeedVar = "PullSpeed", Gravity = 20,
                MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
                MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0, IdealDistanceVar = "PullLength" } },
          } },
        } },
        { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "ViQKnockback",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 230, OffsetAngle = 0, PositionVar = "Push" } },
          { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Unit", PointVar = "Push", DestVar = "PushLength" } },
          { Function = BBMath, Params = { Src1Var = "PushLength", Src1Value = 0, Src2Value = 0.45, DestVar = "PushSpeed",
              MathOp = MO_DIVIDE } },
          { Function = BBMath, Params = { Src1Var = "PushSpeed", Src1Value = 0, Src2Value = 1, DestVar = "PushSpeed", MathOp = MO_MAX } },
          { Function = BBIfHasBuff, Params = { OwnerVar = "Unit", AttackerVar = "Owner", BuffName = "ViQKnockback" }, SubBlocks = {
            { Function = BBMove, Params = { UnitVar = "Unit", TargetVar = "Push", Speed = 0, SpeedVar = "PushSpeed", Gravity = 15,
                MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
                MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0, IdealDistanceVar = "PushLength" } },
          } },
        } },
      } },
    } },
  } },
}

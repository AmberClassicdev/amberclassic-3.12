-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vault Breaker's strikes on the way: three quarters of the damage to minions
-- and monsters (tooltip), a stack of Denting Blows each. The first champion stops Vi and is pushed to about 230 in front of her in a third
-- of a second (Riot: 26 pushes, most 220 to 245).
-- The strike reaches further than the missile's head (3.11 to 3.13 replays: a median of 155 ahead of it, champions and minions).
LineMissileReachesAhead312 = 125
TargetExecuteBuildingBlocks = {
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ViQDash" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "ViQMarker" }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ViQMarker",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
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
      { Function = BBGetSlotSpellInfo, Params = { DestVar = "WLevel", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
      { Function = BBIf, Params = { Src1Var = "WLevel", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
            { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Dents", TargetVar = "Target", CasterVar = "Owner",
                BuffName = "ViWProc" } },
            { Function = BBIf, Params = { Src1Var = "Dents", Value2 = 2, CompareOp = CO_LESS_THAN }, SubBlocks = {
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ViWProc",
                  BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 3,
                  NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                  IsHiddenOnClient = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBSpellBuffClear, Params = { TargetVar = "Target", BuffName = "ViWProc" } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViWBuff",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                  NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                  IsHiddenOnClient = false } },
              { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ViWShred",
                    BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatDehancer, MaxStack = 1,
                    NumberOfStacks = 1, Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                    IsHiddenOnClient = false } },
              } },
              { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
                { Function = BBSetVarInTable, Params = { DestVar = "Epic", SrcValue = 0 } },
                { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Who" } },
                { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Dragon", CompareOp = CO_EQUAL }, SubBlocks = {
                  { Function = BBSetVarInTable, Params = { DestVar = "Epic", SrcValue = 1 } },
                } },
                { Function = BBIf, Params = { Src1Var = "Who", Value2 = "Worm", CompareOp = CO_EQUAL }, SubBlocks = {
                  { Function = BBSetVarInTable, Params = { DestVar = "Epic", SrcValue = 1 } },
                } },
                { Function = BBIf, Params = { Src1Var = "Epic", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
                  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ViWShredEpic",
                      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                      Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
                } },
                { Function = BBElse, Params = {}, SubBlocks = {
                  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ViWShred",
                      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Shred, MaxStack = 1, NumberOfStacks = 1,
                      Duration = 4, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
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
              { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Target", Function = GetMaxHealth,
                  PARType = PAR_MANA } },
              { Function = BBMath, Params = { Src1Var = "MaxHealth", Src1Value = 0, Src2Var = "Percent", Src2Value = 0,
                  DestVar = "DentDamage", MathOp = MO_MULTIPLY } },
              { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
                { Function = BBMath, Params = { Src1Var = "DentDamage", Src1Value = 0, Src2Value = 300, DestVar = "DentDamage",
                    MathOp = MO_MIN } },
              } },
              { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target",
                  Damage = 0, DamageVar = "DentDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC,
                  PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
                  IgnoreDamageCrit = false } },
            } },
          } },
        } },
      } },
      { Function = BBSetVarInTable, Params = { DestVar = "Hit", SrcVar = "ViQDamage", SrcVarTable = "CharVars" } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Hit", Src1Value = 0, Src2Value = 0.75, DestVar = "Hit", MathOp = MO_MULTIPLY } },
      } },
      { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_tar.troy", BindObjectVar = "Target", BoneName = "Spine",
            TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
        { Function = BBSpellEffectCreate, Params = { EffectName = "Vi_Q_Minion_tar.troy", BindObjectVar = "Target", BoneName = "Spine",
            TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
            UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
          DamageVar = "Hit", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
          SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      -- Minions and monsters are thrown to where she is, in half a second (3.11 to 3.13 replays: 548 of 556 that lived).
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "Pulled", SrcValue = 1 } },
        { Function = BBGetUnitSkinName, Params = { TargetVar = "Target", DestVar = "Who" } },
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
          { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "Pull", DestVar = "PullLength" } },
          { Function = BBMath, Params = { Src1Var = "PullLength", Src1Value = 0, Src2Value = 0.5, DestVar = "PullSpeed", MathOp = MO_DIVIDE } },
          { Function = BBMath, Params = { Src1Var = "PullSpeed", Src1Value = 0, Src2Value = 1, DestVar = "PullSpeed", MathOp = MO_MAX } },
          { Function = BBMove, Params = { UnitVar = "Target", TargetVar = "Pull", Speed = 0, SpeedVar = "PullSpeed", Gravity = 20,
              MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
              MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0, IdealDistanceVar = "PullLength" } },
        } },
      } },
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ViQKnockback",
            BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockback, MaxStack = 1, NumberOfStacks = 1,
            Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 230, OffsetAngle = 0, PositionVar = "Push" } },
        { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "Push", DestVar = "PushLength" } },
        { Function = BBMath, Params = { Src1Var = "PushLength", Src1Value = 0, Src2Value = 0.45, DestVar = "PushSpeed", MathOp = MO_DIVIDE } },
        { Function = BBMath, Params = { Src1Var = "PushSpeed", Src1Value = 0, Src2Value = 1, DestVar = "PushSpeed", MathOp = MO_MAX } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Owner", BuffName = "ViQKnockback" }, SubBlocks = {
          { Function = BBMove, Params = { UnitVar = "Target", TargetVar = "Push", Speed = 0, SpeedVar = "PushSpeed", Gravity = 15,
              MoveBackBy = 0, MovementType = FURTHEST_WITHIN_RANGE, MovementOrdersType = CANCEL_ORDER,
              MovementOrdersFacing = FACE_MOVEMENT_DIRECTION, IdealDistance = 0, IdealDistanceVar = "PushLength" } },
        } },
      } },
    } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
      { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ViQDash", ResetDuration = 0 } },
    } },
  } },
}

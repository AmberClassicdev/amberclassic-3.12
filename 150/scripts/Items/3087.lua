-- NOT RETAIL. Statikk Shiv (3.12). Client text of 3.12: "[client text]" Riot's
-- 3.12 replays: ItemStatikShankCharge, one stack for each charge, 10 for an attack and one for about 20 units of movement (1 600 steps read
-- against the speed the items give); all the damage in the frame of the hit; one critical roll for the whole chain, apart from the
-- attack's, and a critical attack makes it critical too (wiki, 2013). 400 between two targets: the same replays, a unit at 391 is struck and
-- those at 401 to 472 are not (chains of fewer than four targets).
OnActivateBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Last", PositionVarTable = "InstanceVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Steps", DestVarTable = "InstanceVars", SrcValue = 0 } },
}
OnDeactivateBuildingBlocks = {
  { Function = BBSpellBuffClear, Params = { TargetVar = "Owner", BuffName = "ItemStatikShankCharge" } },
}
UpdateSelfBuffActionsBuildingBlocks = {
  { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Owner", PointVar = "Last", PointVarTable = "InstanceVars",
      DestVar = "Moved" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Last", PositionVarTable = "InstanceVars" } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3087},
        DestVar = "Counted" } },
    { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Moved", Src2Value = 0,
          DestVar = "Steps", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 20, DestVar = "Count",
          MathOp = MO_DIVIDE } },
      { Function = BBMath, Params = { Src1Var = "Count", Src1Value = 0, Src2Value = 0, DestVar = "Count", MathOp = MO_ROUNDDOWN } },
      { Function = BBIf, Params = { Src1Var = "Count", Value2 = 1, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Count", Src1Value = 0, Src2Value = 20, DestVar = "Used", MathOp = MO_MULTIPLY } },
        { Function = BBMath, Params = { Src1Var = "Steps", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Used", Src2Value = 0,
            DestVar = "Steps", DestVarTable = "InstanceVars", MathOp = MO_SUBTRACT } },
        { Function = BBMath, Params = { Src1Var = "Count", Src1Value = 0, Src2Value = 100, DestVar = "Count", MathOp = MO_MIN } },
        { Function = BBGetBuffCountFromAll, Params = { BuffName = "ItemStatikShankCharge", DestVar = "Held", TargetVar = "Owner" } },
        { Function = BBIf, Params = { Src1Var = "Held", Value2 = 100, CompareOp = CO_LESS_THAN }, SubBlocks = {
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemStatikShankCharge",
              BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 100,
              NumberOfStacks = 0, NumberOfStacksVar = "Count", Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0,
              CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3087},
          DestVar = "Counted" } },
      { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
        { Function = BBGetBuffCountFromAll, Params = { BuffName = "ItemStatikShankCharge", DestVar = "Held", TargetVar = "Owner" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Full", SrcValue = false } },
        { Function = BBIf, Params = { Src1Var = "Held", Value2 = 100, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "BoltHit", Src1VarTable = "CharVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
              { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
                { Function = BBSetVarInTable, Params = { DestVar = "Full", SrcValue = true } },
              } },
            } },
          } },
        } },
        -- An attack on a ward does not use the charges (patch notes, V3.03).
        { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Full", SrcValue = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Full", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSpellBuffClear, Params = { TargetVar = "Owner", BuffName = "ItemStatikShankCharge" } },
          { Function = BBSetVarInTable, Params = { DestVar = "Shock", SrcValue = 100 } },
          { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Owner", DestVar = "Chance" } },
          { Function = BBSetVarInTable, Params = { DestVar = "Crits", SrcValue = false } },
          { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Critical, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Crits", SrcValue = true } },
          } },
          { Function = BBIf, Params = { CompareOp = CO_RANDOM_CHANCE_LESS_THAN, Value1 = 0, Value1Var = "Chance", Src1Var = "Chance" }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Crits", SrcValue = true } },
          } },
          { Function = BBIf, Params = { Src1Var = "Crits", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBGetStat, Params = { Stat = GetFlatCritDamageMod, TargetVar = "Owner", DestVar = "Extra" } },
            { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Value = 2, DestVar = "Extra", MathOp = MO_ADD } },
            { Function = BBMath, Params = { Src1Var = "Shock", Src1Value = 0, Src2Var = "Extra", Src2Value = 0, DestVar = "Shock",
                MathOp = MO_MULTIPLY } },
          } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "kennen_btl_beam.troy", BindObjectVar = "Owner", BoneName = "Head",
              TargetObjectVar = "Target", TargetBoneName = "Root", Flags = 0, SpecificUnitOnlyVar = "Nothing",
              SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ItemStatikShank",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 0.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
          { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
              DamageVar = "Shock", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
              SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
          -- The buffs a hit adds are placed once the hook is over, so the chain compares the units it has struck itself.
          { Function = BBSetVarInTable, Params = { DestVar = "FoundSecond", SrcValue = false } },
          { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 400,
              Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Near", MaximumUnitsToPick = 2 }, SubBlocks = {
            { Function = BBIf, Params = { Src1Var = "FoundSecond", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBIf, Params = { Src1Var = "Near", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                { Function = BBSetVarInTable, Params = { DestVar = "Second", SrcVar = "Near" } },
                { Function = BBSetVarInTable, Params = { DestVar = "FoundSecond", SrcValue = true } },
              } },
            } },
          } },
          { Function = BBIf, Params = { Src1Var = "FoundSecond", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSpellEffectCreate, Params = { EffectName = "kennen_btl_beam.troy", BindObjectVar = "Target", BoneName = "Head",
                TargetObjectVar = "Second", TargetBoneName = "Root", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
                SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Second", AttackerVar = "Owner", BuffName = "ItemStatikShank",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                Duration = 0.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Second", Damage = 0,
                DamageVar = "Shock", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
            { Function = BBSetVarInTable, Params = { DestVar = "FoundThird", SrcValue = false } },
            { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Second", Range = 400,
                Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Near", MaximumUnitsToPick = 3 }, SubBlocks = {
              { Function = BBIf, Params = { Src1Var = "FoundThird", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
                { Function = BBIf, Params = { Src1Var = "Near", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                  { Function = BBIf, Params = { Src1Var = "Near", Src2Var = "Second", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                    { Function = BBSetVarInTable, Params = { DestVar = "Third", SrcVar = "Near" } },
                    { Function = BBSetVarInTable, Params = { DestVar = "FoundThird", SrcValue = true } },
                  } },
                } },
              } },
            } },
            { Function = BBIf, Params = { Src1Var = "FoundThird", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBSpellEffectCreate, Params = { EffectName = "kennen_btl_beam.troy", BindObjectVar = "Second", BoneName = "Head",
                  TargetObjectVar = "Third", TargetBoneName = "Root", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                  SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
                  SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Third", AttackerVar = "Owner", BuffName = "ItemStatikShank",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 0.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Third", Damage = 0,
                  DamageVar = "Shock", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                  SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
              { Function = BBSetVarInTable, Params = { DestVar = "FoundFourth", SrcValue = false } },
              { Function = BBForNClosestUnitsInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Third", Range = 400,
                  Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Near", MaximumUnitsToPick = 4 }, SubBlocks = {
                { Function = BBIf, Params = { Src1Var = "FoundFourth", Value2 = false, CompareOp = CO_EQUAL }, SubBlocks = {
                  { Function = BBIf, Params = { Src1Var = "Near", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                    { Function = BBIf, Params = { Src1Var = "Near", Src2Var = "Second", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                      { Function = BBIf, Params = { Src1Var = "Near", Src2Var = "Third", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                        { Function = BBSetVarInTable, Params = { DestVar = "Fourth", SrcVar = "Near" } },
                        { Function = BBSetVarInTable, Params = { DestVar = "FoundFourth", SrcValue = true } },
                      } },
                    } },
                  } },
                } },
              } },
              { Function = BBIf, Params = { Src1Var = "FoundFourth", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
                { Function = BBSpellEffectCreate, Params = { EffectName = "kennen_btl_beam.troy", BindObjectVar = "Third", BoneName = "Head",
                    TargetObjectVar = "Fourth", TargetBoneName = "Root", Flags = 0, SpecificUnitOnlyVar = "Nothing",
                    SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
                    SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
                { Function = BBSpellBuffAdd, Params = { TargetVar = "Fourth", AttackerVar = "Owner", BuffName = "ItemStatikShank",
                    BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                    Duration = 0.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
                { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Fourth", Damage = 0,
                    DamageVar = "Shock", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
                    SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
              } },
            } },
          } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBIf, Params = { Src1Var = "Held", Value2 = 100, CompareOp = CO_LESS_THAN }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemStatikShankCharge",
                BuffAddType = BUFF_STACKS_AND_RENEWS, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 100,
                NumberOfStacks = 10, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}

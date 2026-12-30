-- NOT RETAIL. Iceborn Gauntlet (3.12). Client text of 3.12: "+10% Cooldown Reduction" (not unique), "[client text]" Order between the four items: Lich Bane, Trinity Force,
-- Iceborn Gauntlet, Sheen (wiki, 2013). Riot's 3.12 replays (987 charges): a buff of 10 seconds, 1.50 seconds on the slot of every
-- Spellblade item when the attack lands, and no new charge before that time. The text says 2 seconds: the replays win. Damage: 1.25 of the
-- base attack damage on the target, in the hit, and on the enemies near it. The field slows whatever Spellblade item deals the damage; its
-- radius is 285, 210 for a ranged holder (wiki, 2013).
ItemOnSpellCastBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "DoesntTriggerSpellCasts", Src1VarTable = "SpellVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Owner", CasterVar = "Owner", BuffName = "SheenDelay" }, SubBlocks = {
      { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "SpellbladeBase",
          DestVarTable = "CharVars" } },
      { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "SpellbladePower",
          DestVarTable = "CharVars" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemFrozenFist",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
          Duration = 10, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
}
ItemOnHitUnitBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Dodge, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "HitResult", Value2 = HIT_Miss, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "BoltHit", Src1VarTable = "CharVars", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBGetTime, Params = { DestVar = "Now" } },
        { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = false } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "Sheen" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LichBane" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ItemFrozenFist" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "SpellbladeHit", Src1VarTable = "CharVars", Src2Var = "Now", CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = true } },
        } },
        { Function = BBIf, Params = { Src1Var = "LastFire", Src1VarTable = "InstanceVars", Src2Var = "Now", CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = false } },
        } },
        -- An attack on a ward does not use the charge (patch notes, V3.03).
        { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Nothing", BuffName = "SharedWardBuff" }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "Fires", SrcValue = false } },
        } },
        { Function = BBIf, Params = { Src1Var = "Fires", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "LastFire", DestVarTable = "InstanceVars", SrcVar = "Now" } },
          { Function = BBSetVarInTable, Params = { DestVar = "SpellbladeHit", DestVarTable = "CharVars", SrcVar = "Now" } },
          { Function = BBSetItemCooldown312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", Src = 1.5 } },
          { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot", ItemIDs = {3025},
              DestVar = "Counted" } },
          { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
            { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = false } },
            { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_RANGED }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
            } },
            { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "JudicatorRighteousFury" }, SubBlocks = {
              { Function = BBSetVarInTable, Params = { DestVar = "Far", SrcValue = true } },
            } },
            { Function = BBIf, Params = { Src1Var = "Far", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
              { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
                  ItemIDs = {3100, 3078, 3025, 3057}, DestVar = "Counted" } },
              { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
                { Function = BBMath, Params = { Src1Var = "SpellbladeBase", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1.25,
                    DestVar = "Extra", MathOp = MO_MULTIPLY } },
                { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Extra", Src2Value = 0,
                    DestVar = "DamageAmount", MathOp = MO_ADD } },
                { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 210,
                    Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
                  { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit",
                        Damage = 0, DamageVar = "Extra", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC,
                        PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
                        IgnoreDamageCrit = true } },
                  } },
                } },
              } },
              { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "Here" } },
              { Function = BBSetVarInTable, Params = { DestVar = "Radius", DestVarTable = "NextBuffVars", SrcValue = 210 } },
              { Function = BBSetVarInTable, Params = { DestVar = "Small", DestVarTable = "NextBuffVars", SrcValue = true } },
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
              { Function = BBSpawnMinion, Params = { Name = "k", Skin = "TestCubeRender", AiScript = "idle.lua", PosVar = "Here",
                  Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true,
                  MagicImmune = true, IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Field",
                  GoldRedirectTargetVar = "Owner" } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Field", AttackerVar = "Owner", BuffName = "ExpirationTimer",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 2.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Field", AttackerVar = "Owner", BuffName = "ItemFrozenFistField",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
            { Function = BBElse, Params = {}, SubBlocks = {
              { Function = BBIsCountedCopy312, Params = { OwnerVar = "Owner", SlotNumber = 0, SlotNumberVar = "Slot",
                  ItemIDs = {3100, 3078, 3025, 3057}, DestVar = "Counted" } },
              { Function = BBIf, Params = { Src1Var = "Counted", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
                { Function = BBMath, Params = { Src1Var = "SpellbladeBase", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1.25,
                    DestVar = "Extra", MathOp = MO_MULTIPLY } },
                { Function = BBMath, Params = { Src1Var = "DamageAmount", Src1Value = 0, Src2Var = "Extra", Src2Value = 0,
                    DestVar = "DamageAmount", MathOp = MO_ADD } },
                { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Target", Range = 285,
                    Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
                  { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
                    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit",
                        Damage = 0, DamageVar = "Extra", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC,
                        PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false,
                        IgnoreDamageCrit = true } },
                  } },
                } },
              } },
              { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "Here" } },
              { Function = BBSetVarInTable, Params = { DestVar = "Radius", DestVarTable = "NextBuffVars", SrcValue = 285 } },
              { Function = BBSetVarInTable, Params = { DestVar = "Small", DestVarTable = "NextBuffVars", SrcValue = false } },
              { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
              { Function = BBSpawnMinion, Params = { Name = "k", Skin = "TestCubeRender", AiScript = "idle.lua", PosVar = "Here",
                  Team = TEAM_NEUTRAL, TeamVar = "TeamID", Stunned = true, Rooted = true, Silenced = false, Invulnerable = true,
                  MagicImmune = true, IgnoreCollision = true, Placemarker = true, VisibilitySize = 0, DestVar = "Field",
                  GoldRedirectTargetVar = "Owner" } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Field", AttackerVar = "Owner", BuffName = "ExpirationTimer",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 2.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
              { Function = BBSpellBuffAdd, Params = { TargetVar = "Field", AttackerVar = "Owner", BuffName = "ItemFrozenFistField",
                  BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Aura, MaxStack = 1, NumberOfStacks = 1,
                  Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
            } },
          } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "Sheen", ResetDuration = 0 } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LichBane", ResetDuration = 0 } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ItemFrozenFist",
              ResetDuration = 0 } },
          { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "SheenDelay",
              BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
              Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        } },
      } },
    } },
  } },
}
UpdateSelfBuffStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentCooldownMod, TargetVar = "Owner", Delta = -0.1 } },
}

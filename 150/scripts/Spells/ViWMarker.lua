-- NOT RETAIL: written for Amberline (150/scripts/README.md). Denting Blows (W): each attack on a unit adds a stack (ViWProc, 4 s); the
-- third uses them up (see ViWProc). Before an attack that will do so Riot swaps her attack clips for Spell3, or Spell3_a when it is
-- Excessive Force's.
BuffOnPreAttackBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Dents", SrcValue = 0 } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBGetBuffCountFromCaster, Params = { DestVar = "Dents", TargetVar = "Target", CasterVar = "Owner", BuffName = "ViWProc" } },
    } },
  } },
  { Function = BBIf, Params = { Src1Var = "Dents", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "ViE" }, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "Spell3_a", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OverrideAnim = "Spell3_a", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack3", OverrideAnim = "Spell3_a", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Crit", OverrideAnim = "Spell3_a", OwnerVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Attack3", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
      { Function = BBOverrideAnimation, Params = { ToOverrideAnim = "Crit", OverrideAnim = "Spell3", OwnerVar = "Owner" } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack1", OwnerVar = "Owner" } },
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack2", OwnerVar = "Owner" } },
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Attack3", OwnerVar = "Owner" } },
    { Function = BBClearOverrideAnimation, Params = { ToOverrideAnim = "Crit", OwnerVar = "Owner" } },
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
                { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
                { Function = BBSpellEffectCreate, Params = { EffectName = "VI_ArmorShred_Dragon.troy", BindObjectVar = "Target",
                    TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
                    UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
                    SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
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
  } },
}

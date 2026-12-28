-- NOT RETAIL: written for Amberline (150/scripts/README.md). Blood Price: every third attack that lands deals Effect2 (+ Coefficient2 x
-- bonus attack damage) besides, as damage of its own (Riot), for Effect4 percent of that in health, which goes into the well. Attacks on
-- structures neither count nor use it up (Riot, 3.11 replays; wiki, October 2013).
PersistsThroughDeath = true
OnBuffActivateBuildingBlocks = {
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
  { Function = BBIf, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHPowerBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHPowerBuff",
      ResetDuration = 0 } },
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
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
        { Function = BBIf, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
          { Function = BBSetVarInTable, Params = { DestVar = "AatroxHits", DestVarTable = "CharVars", SrcValue = 0 } },
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHPowerBuff",
              ResetDuration = 0 } },
          { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
              SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
          { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
          { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 2, SpellName = "AatroxW", LevelVar = "Level" } },
          { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 2, SpellName = "AatroxW" } },
          { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
          { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
              DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
          { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
              MathOp = MO_ADD } },
          { Function = BBGetSpellEffect, Params = { DestVar = "Part", Effect = 4, SpellName = "AatroxW", LevelVar = "Level" } },
          { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Price",
              MathOp = MO_MULTIPLY } },
          { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Value = 0.01, DestVar = "Price", MathOp = MO_MULTIPLY } },
          { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
          { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Value = 1, DestVar = "Left", MathOp = MO_SUBTRACT } },
          { Function = BBMath, Params = { Src1Var = "Price", Src1Value = 0, Src2Var = "Left", Src2Value = 0, DestVar = "Paid",
              MathOp = MO_MIN } },
          { Function = BBMath, Params = { Src1Var = "Paid", Src1Value = 0, Src2Value = 0, DestVar = "Paid", MathOp = MO_MAX } },
          { Function = BBMath, Params = { Src1Var = "Paid", Src1Value = 0, Src2Value = -1, DestVar = "Loss", MathOp = MO_MULTIPLY } },
          { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Loss" } },
          { Function = BBIncPAR, Params = { TargetVar = "Owner", Delta = 0, PARType = PAR_OTHER, DeltaVar = "Paid" } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_basic_hit_effect_03.troy", BindObjectVar = "Target",
              TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
          { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
              DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1,
              SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBMath, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
              DestVar = "AatroxHits", DestVarTable = "CharVars", MathOp = MO_ADD } },
          { Function = BBIf, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Value2 = 2,
              CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHPowerBuff",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}

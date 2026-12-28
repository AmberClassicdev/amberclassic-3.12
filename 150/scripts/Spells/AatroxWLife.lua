-- NOT RETAIL: written for Amberline (150/scripts/README.md). Blood Thirst: every third attack that lands heals him for Effect3 (+
-- Coefficient x bonus attack damage), Effect1 percent more below half of his health. Attacks on structures neither count nor use it up
-- (Riot, 3.11 replays; wiki, October 2013).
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
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWParticle",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
  { Function = BBIf, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Value2 = 2, CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHLifeBuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
        Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHLifeBuff",
      ResetDuration = 0 } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWParticle", ResetDuration = 0 } },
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
          { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHLifeBuff",
              ResetDuration = 0 } },
          { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
              SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
          { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
          { Function = BBGetSpellEffect, Params = { DestVar = "Gain", Effect = 3, SpellName = "AatroxW", LevelVar = "Level" } },
          { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "AatroxW" } },
          { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
          { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
              DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
          { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Gain",
              MathOp = MO_ADD } },
          { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
          { Function = BBGetPAROrHealth, Params = { DestVar = "Most", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
          { Function = BBMath, Params = { Src1Var = "Most", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
          { Function = BBIf, Params = { Src1Var = "Health", Src2Var = "Half", CompareOp = CO_LESS_THAN }, SubBlocks = {
            { Function = BBGetSpellEffect, Params = { DestVar = "More", Effect = 1, SpellName = "AatroxW", LevelVar = "Level" } },
            { Function = BBMath, Params = { Src1Var = "More", Src1Value = 0, Src2Value = 0.01, DestVar = "More", MathOp = MO_MULTIPLY } },
            { Function = BBMath, Params = { Src1Var = "More", Src1Value = 0, Src2Value = 1, DestVar = "More", MathOp = MO_ADD } },
            { Function = BBMath, Params = { Src1Var = "Gain", Src1Value = 0, Src2Var = "More", Src2Value = 0, DestVar = "Gain",
                MathOp = MO_MULTIPLY } },
          } },
          { Function = BBIncHealth, Params = { TargetVar = "Owner", HealerVar = "Owner", Delta = 0, DeltaVar = "Gain" } },
          { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_W_Life_Self.troy", BindObjectVar = "Owner",
              TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
              UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
              SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
        } },
        { Function = BBElse, Params = {}, SubBlocks = {
          { Function = BBMath, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Src1Value = 0, Src2Value = 1,
              DestVar = "AatroxHits", DestVarTable = "CharVars", MathOp = MO_ADD } },
          { Function = BBIf, Params = { Src1Var = "AatroxHits", Src1VarTable = "CharVars", Value2 = 2,
              CompareOp = CO_GREATER_THAN_OR_EQUAL }, SubBlocks = {
            { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "AatroxWONHLifeBuff",
                BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1,
                NumberOfStacks = 1, Duration = 25000, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false,
                IsHiddenOnClient = false } },
          } },
        } },
      } },
    } },
  } },
}

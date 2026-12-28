-- NOT RETAIL: written for Amberline (150/scripts/README.md). Vicious Strikes (W), 3.12.0.258: for 6 s (tooltip) Effect1 percent attack
-- speed and Effect2 percent life steal, and every heal he receives is 1 percent larger for each Effect3 percent of health he misses. Riot =
-- the 3.12 replay with Olaf (one game). His whole life steal and his health regeneration are larger by that factor as numbers (0.106 for 9
-- percent at 0.437 missing), and an attack heals the damage times that number and no more; the engine tells this hook when the heal is life
-- steal, which it leaves alone.
SelfExecuteBuildingBlocks = {
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "OlafFrenziedStrikes",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 6, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
}
OnBuffActivateBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "Steal", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 1, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Speed", DestVarTable = "InstanceVars", Effect = 1,
      SpellName = "OlafFrenziedStrikes", LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Speed", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Speed",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Flat", DestVarTable = "InstanceVars", Effect = 2, SpellName = "OlafFrenziedStrikes",
      LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Flat", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 0.01, DestVar = "Flat",
      DestVarTable = "InstanceVars", MathOp = MO_MULTIPLY } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Per", DestVarTable = "InstanceVars", Effect = 3, SpellName = "OlafFrenziedStrikes",
      LevelVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Extra", DestVarTable = "InstanceVars", SrcValue = 0 } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_viciousStrikes_weapon_glow.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_CSTM_WEAPON_3", TargetObjectVar = "Owner", TargetBoneName = "BUFFBONE_CSTM_WEAPON_2", Flags = 0,
      EffectIDVar = "Glow2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_viciousStrikes_weapon_glow.troy", BindObjectVar = "Owner",
      BoneName = "BUFFBONE_CSTM_WEAPON_7", TargetObjectVar = "Owner", TargetBoneName = "BUFFBONE_CSTM_WEAPON_4", Flags = 0,
      EffectIDVar = "Glow4", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentAttackSpeedMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Speed",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "Now", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
  { Function = BBGetPAROrHealth, Params = { DestVar = "MaxHealth", OwnerVar = "Owner", Function = GetMaxHealth, PARType = PAR_MANA } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Var = "MaxHealth", Src2Value = 0, DestVar = "Part",
      MathOp = MO_DIVIDE } },
  { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Part", Src2Value = 0, DestVar = "Missing", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Missing", Src1Value = 0, Src2Var = "Per", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Extra", DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
  { Function = BBGetStat, Params = { Stat = GetPercentLifeStealMod, TargetVar = "Owner", DestVar = "Steal" } },
  { Function = BBMath, Params = { Src1Var = "Steal", Src1Value = 0, Src2Var = "Steal", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Steal", MathOp = MO_SUBTRACT } },
  { Function = BBMath, Params = { Src1Var = "Steal", Src1Value = 0, Src2Var = "Flat", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Whole", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Whole", Src1Value = 0, Src2Var = "Extra", Src2VarTable = "InstanceVars", Src2Value = 0,
      DestVar = "Gain", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Flat", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Var = "Gain", Src2Value = 0,
      DestVar = "Steal", DestVarTable = "InstanceVars", MathOp = MO_ADD } },
  { Function = BBIncStat, Params = { Stat = IncPercentLifeStealMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Steal",
      DeltaVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentHPRegenMod, TargetVar = "Owner", Delta = 0, DeltaVar = "Extra",
      DeltaVarTable = "InstanceVars" } },
}
BuffOnHealBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "IsLifeSteal", Value2 = true, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
    { Function = BBMath, Params = { Src1Value = 1, Src2Var = "Extra", Src2VarTable = "InstanceVars", Src2Value = 0, DestVar = "Factor",
        MathOp = MO_ADD } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "Factor", Src2Value = 0, DestVar = "EffectiveHeal",
        MathOp = MO_MULTIPLY } },
    { Function = BBSetReturnValue, Params = { SrcVar = "EffectiveHeal" } },
  } },
}
BuffOnHitUnitBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_viciousStrikes_heal.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Glow4", EffectIDVarTable = "InstanceVars" } },
}

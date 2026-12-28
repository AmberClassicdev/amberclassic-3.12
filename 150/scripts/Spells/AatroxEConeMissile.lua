-- NOT RETAIL: written for Amberline (150/scripts/README.md). A side blade: Effect1 (+ Coefficient x ability power + Coefficient2 x bonus
-- attack damage) of AatroxE and Effect2 percent of slow for Effect4 s. The buff of the same name is the slow; Aatrox_E_Slow goes with it
-- (Riot, 470 of 471).
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "MoveSpeedMod", RequiredVarTable = "InstanceVars" } },
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0,
      DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_E_Slow.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
BuffOnUpdateStatsBuildingBlocks = {
  { Function = BBIncStat, Params = { Stat = IncPercentMultiplicativeMovementSpeedMod, TargetVar = "Owner", Delta = 0,
      DeltaVar = "MoveSpeedMod", DeltaVarTable = "InstanceVars" } },
}
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 2, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Target", CasterVar = "Owner", BuffName = "AatroxEHit" }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "AatroxEHit",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
        Duration = 2, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "AatroxE", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "AatroxE" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "Ratio", Coefficient = 2, SpellName = "AatroxE" } },
    { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "Bonus" } },
    { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Var = "Ratio", Src2Value = 0, DestVar = "Bonus",
        MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Slowed", Effect = 2, SpellName = "AatroxE", LevelVar = "Level" } },
    { Function = BBGetSpellEffect, Params = { DestVar = "SlowTime", Effect = 4, SpellName = "AatroxE", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "Slowed", Src1Value = 0, Src2Value = -0.01, DestVar = "MoveSpeedMod",
        DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "AatroxEConeMissile",
        BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0,
        DurationVar = "SlowTime", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Aatrox_EMissile_Hit.troy", BindObjectVar = "Target",
      BoneName = "C_BUFFBONE_GLB_CHEST_LOC", TargetObjectVar = "Nothing", OrientTowardsVar = "AatroxBlades",
      OrientTowardsVarTable = "CharVars", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fx", EffectIDVarTable = "InstanceVars" } },
}

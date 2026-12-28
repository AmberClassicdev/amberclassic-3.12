-- NOT RETAIL: written for Amberline (150/scripts/README.md). A unit struck by Alpha Strike takes its damage once the strike has ended:
-- Effect1 + Coefficient x total attack damage, physical, and Effect3 more for minions and monsters. A critical strike, rolled for each
-- unit, adds Effect6 of his attack damage, more with a larger critical bonus (wiki: 0.9 with Infinity Edge).
-- AlphaStrikeTeleport ends this buff on every unit at once; the update below is for a strike that ended without it (Master Yi dead).
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "AlphaStrike" }, SubBlocks = {
    { Function = BBIfNotHasBuff, Params = { OwnerVar = "Attacker", CasterVar = "Attacker", BuffName = "AlphaStrikeTeleport" }, SubBlocks = {
      { Function = BBSpellBuffRemoveCurrent, Params = { TargetVar = "Owner" } },
    } },
  } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "AlphaStrike", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "AlphaStrike" } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Attacker", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "More", Effect = 3, SpellName = "AlphaStrike", LevelVar = "Level" } },
      { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "More", Src2Value = 0, DestVar = "Damage",
          MathOp = MO_ADD } },
    } },
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_Q_Hit.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
    { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Attacker", DestVar = "CritChance" } },
    { Function = BBIf, Params = { Src1Var = "CritChance", CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
      { Function = BBGetSpellEffect, Params = { DestVar = "Share", Effect = 6, SpellName = "AlphaStrike" } },
      { Function = BBGetStat, Params = { Stat = GetFlatCritDamageMod, TargetVar = "Attacker", DestVar = "CritBonus" } },
      { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Value = 1, DestVar = "CritBonus", MathOp = MO_ADD } },
      { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Var = "Share", Src2Value = 0, DestVar = "CritBonus",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "CritBonus", Src1Value = 0, Src2Var = "ScalingStat", Src2Value = 0, DestVar = "CritBonus",
          MathOp = MO_MULTIPLY } },
      { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "CritBonus", Src2Value = 0, DestVar = "Damage",
          MathOp = MO_ADD } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_Q_Crit_tar.troy", BindObjectVar = "Owner",
          TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
    } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner", Damage = 0,
        DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
  } },
}

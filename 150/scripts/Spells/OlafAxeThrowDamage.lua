-- NOT RETAIL: written for Amberline (150/scripts/README.md). Undertow's hit: Effect1 + Coefficient x bonus attack damage, physical; not a
-- stealthed minion or monster Olaf cannot see. Pentakill Olaf (skin 4) has his own second effect (3.12 stub).
IsDeathRecapSource = true
OnBuffActivateBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Attacker", SkinIDVar = "Skin" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_axeThrow_tar.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
      FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false, SendsCaster = true } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 4, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_pentakill_axeThrow_tar_02.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_axeThrow_tar_02.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "olaf_axeThrow_tar_03.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Attacker", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "OlafAxeThrowCast", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "OlafAxeThrowCast" } },
  { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Attacker", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "Seen", SrcValue = true } },
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
    { Function = BBCanSeeTarget, Params = { ViewerVar = "Attacker", TargetVar = "Owner", ResultVar = "Seen" } },
  } },
  { Function = BBIf, Params = { Src1Var = "Seen", Value2 = true, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner", Damage = 0,
        DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}

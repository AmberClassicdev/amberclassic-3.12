-- NOT RETAIL: written for Amberline (150/scripts/README.md). Piercing Light (Q), 3.12.0.258. On a champion that moves it aims 80 units
-- ahead (patch notes, V3.12; the 3.12 replays: the line passes 44 to 83 ahead of where the champion is a moment later). The line is set at
-- the cast (lucian_q_laser_red, 1140 units long from Lucian, drawn from 100 units on: Riot) and burns 0.35 s later every enemy within 50 of
-- it (patch notes, V3.12: a width of 100 instead of 120, though the record's LineWidth is still 60; champions were hit up to 105 aside in
-- 3.12 and 128 in 3.11), 1100 long (the record's OverrideBaseRange; Riot's 321 hits reach to 1172 along it, unit size included): Effect1 (+
-- Effect2 percent of the bonus attack damage), 75 percent on minions (tooltip), all of it on monsters. Lightslinger is armed at the strike.
CanCastBuildingBlocks = {
  { Function = BBSetReturnValue, Params = { SrcValue = true } },
  { Function = BBIfHasBuff, Params = { OwnerVar = "Owner", AttackerVar = "Owner", BuffName = "LucianR" }, SubBlocks = {
    { Function = BBSetReturnValue, Params = { SrcValue = false } },
  } },
}
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "Here" } },
  { Function = BBOffsetPosition312, Params = { PosVar = "Here", FromVar = "LucianFrom", FromVarTable = "CharVars", ToVar = "LucianTo",
      ToVarTable = "CharVars", Along = 550, Side = 0, ResultVar = "Middle" } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Armed" } },
  { Function = BBMath, Params = { Src1Var = "Armed", Src1Value = 0, Src2Value = 4.5, DestVar = "LucianSoundAt", DestVarTable = "CharVars",
      MathOp = MO_ADD } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "LucianPassiveBuff",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1,
      Duration = 6.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_Q_laser.troy", BindObjectVar = "Nothing", PosHeight312 = 150, PosVar = "Here",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false, TargetPosVar = "LucianTo", TargetPosVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Width", SrcValue = 50 } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "LucianQ", LevelVar = "Level" } },
  { Function = BBSetVarInTable, Params = { DestVar = "ScalingRatio", SrcValue = 0 } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Part", Effect = 2, SpellName = "LucianQ", LevelVar = "Level" } },
  { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Value = 0.01, DestVar = "Part", MathOp = MO_MULTIPLY } },
  { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "Bonus" } },
  { Function = BBMath, Params = { Src1Var = "Part", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Part",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Part", Src2Value = 0, DestVar = "Damage", MathOp = MO_ADD } },
  { Function = BBForEachUnitInTargetRectangle, Params = { AttackerVar = "Owner", CenterVar = "Middle", HalfWidth = 0,
      HalfWidthVar = "Width", HalfLength = 550, Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit" }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "Hurt", SrcVar = "Damage" } },
    { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
      { Function = BBGetTeamID, Params = { TargetVar = "Unit", DestVar = "UnitTeam" } },
      { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
        { Function = BBMath, Params = { Src1Var = "Hurt", Src1Value = 0, Src2Value = 0.75, DestVar = "Hurt", MathOp = MO_MULTIPLY } },
      } },
    } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_Q_tar.troy", BindObjectVar = "Unit", BoneName = "chest",
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_AA_tar.troy", BindObjectVar = "Unit", BoneName = "chest",
        TargetObjectVar = "Unit", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
        DamageVar = "Hurt", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}

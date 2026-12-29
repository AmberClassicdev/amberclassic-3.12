-- NOT RETAIL: written for Amberline (150/scripts/README.md). Inner Flame's blast: it bursts on the first enemy it touches, and only then
-- (Riot: 100 bursts, each with a contact). Every enemy within 250 (the V3.8 note; Riot's furthest was 251) takes Effect1 + Coefficient x
-- ability power, magic, and is slowed by Effect4 percent for 1.5 s (tooltip and Riot).
-- The burst stands on the missile's path, 50 before the centre of the unit it touched (Riot: 50 on average in 99 bursts, 17 to 80 in most), and
-- names that unit's point as its target point.
LineMissileEndsShortOfHit312 = 50
TargetExecuteBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "FlameStruck", PositionVarTable = "CharVars" } },
  { Function = BBSetVarInTable, Params = { DestVar = "FlameHit", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_Qhiteffect_tar.troy", BindObjectVar = "Target",
      TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
}
SpellOnMissileEndBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "FlameHit", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "FlameHit", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_Q_Explosion.troy", BindObjectVar = "Nothing",
        PosVar = "MissileEndPosition", TargetPosVar = "FlameStruck", TargetPosVarTable = "CharVars", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
        SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
        FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "KarmaQ", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "KarmaQ" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "MissileEndPosition", Range = 250,
        Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
      { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
      { Function = BBGetSpellEffect, Params = { DestVar = "Slow", Effect = 4, SpellName = "KarmaQ", LevelVar = "Level" } },
      { Function = BBMath, Params = { Src1Var = "Slow", Src1Value = 0, Src2Value = -0.01, DestVar = "MoveSpeedMod",
          DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "KarmaQMissileSlow",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
          DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
          SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
      { Function = BBIf, Params = { Src1Var = "Unit", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
        { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLeft", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellCooldownTime } },
        { Function = BBMath, Params = { Src1Var = "MantraLeft", Src1Value = 0, Src2Value = 2, DestVar = "MantraLeft", MathOp = MO_SUBTRACT } },
        { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
            SlotType = SpellSlots, SlotNumber = 3, Src = 0, SrcVar = "MantraLeft", BroadcastEvent = false } },
        { Function = BBSpellEffectCreate, Params = { EffectName = "karma_passive_refresh.troy", BindObjectVar = "Owner",
            BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
            SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
            SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
      } },
      { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_Qhiteffect_tar.troy", BindObjectVar = "Unit",
          TargetObjectVar = "Unit", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
    } },
  } },
}

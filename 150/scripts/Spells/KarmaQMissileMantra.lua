-- NOT RETAIL: written for Amberline (150/scripts/README.md). Soulflare, the blast with Mantra: it bursts on the first enemy or at the end
-- of its range (Riot: units hit there too). A struck unit is the middle of the burst's circle (3.7 notes; Riot: the unit's own point, where
-- the missile stopped 25 to 129 away), else the end of the range is. It deals the damage of Inner Flame, with Mantra's Effect1 +
-- Coefficient2 of KarmaQ x ability power more, and leaves a circle of 250 that slows by 50 percent (tooltip) and erupts 1.5 s later
-- (CharScriptKarma) for Mantra's Effect2 + Coefficient x ability power.
-- The missile's own flash stands on its path, 25 before that unit's centre (Riot: 22 on average in 29), and the circle lies on the ground.
LineMissileEndsShortOfHit312 = 25
TargetExecuteBuildingBlocks = {
  { Function = BBSetVarInTable, Params = { DestVar = "SoulflareHit", DestVarTable = "CharVars", SrcValue = 1 } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "FlamePoint", PositionVarTable = "CharVars" } },
  { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
}
SpellOnMissileEndBuildingBlocks = {
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_Qhiteffect_tar.troy", BindObjectVar = "Nothing",
      PosVar = "MissileEndPosition", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBGetGroundHeight, Params = { QueryPosVar = "MissileEndPosition", GroundPosVar = "Middle" } },
  { Function = BBIf, Params = { Src1Var = "SoulflareHit", Src1VarTable = "CharVars", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "SoulflareHit", DestVarTable = "CharVars", SrcValue = 0 } },
    { Function = BBSetVarInTable, Params = { DestVar = "Middle", SrcVar = "FlamePoint", SrcVarTable = "CharVars" } },
  } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "tempkarma_MQexplosion_nova.troy", EffectNameForOtherTeam = "tempkarma_MQexplosion_nova_red.troy", BindObjectVar = "Nothing",
      PosVar = "Middle", TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10,
      SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false, SendsCaster = true } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "KarmaQ", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "KarmaQ" } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "MantraLevel", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Extra", Effect = 1, SpellName = "KarmaMantra", LevelVar = "MantraLevel" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ExtraRatio", Coefficient = 2, SpellName = "KarmaQ" } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "Power" } },
  { Function = BBMath, Params = { Src1Var = "Power", Src1Value = 0, Src2Var = "ExtraRatio", Src2Value = 0, DestVar = "Bonus",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Extra", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Extra", MathOp = MO_ADD } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Extra", Src2Value = 0, DestVar = "Damage", MathOp = MO_ADD } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "Middle", Range = 250,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
    { Function = BBGetBuffRemainingDuration, Params = { TargetVar = "Unit", BuffName = "KarmaQMissileMantraSlow", DestVar = "Left" } },
    { Function = BBIf, Params = { Src1Var = "Left", Value2 = 1.5, CompareOp = CO_LESS_THAN }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "MoveSpeedMod", DestVarTable = "NextBuffVars", SrcValue = -0.5 } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "KarmaQMissileMantraSlow",
          BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
    } },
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
  } },
  { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
  { Function = BBMath, Params = { Src1Var = "Now", Src1Value = 0, Src2Value = 1.5, DestVar = "FlameEnd", DestVarTable = "CharVars",
      MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "LastFlame", DestVarTable = "CharVars", SrcVar = "Now" } },
  { Function = BBSetVarInTable, Params = { DestVar = "FlamePoint", DestVarTable = "CharVars", SrcVar = "Middle" } },
  { Function = BBSetVarInTable, Params = { DestVar = "Flame", DestVarTable = "CharVars", SrcValue = 1 } },
}

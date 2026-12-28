-- NOT RETAIL: written for Amberline (150/scripts/README.md). Tidal Wave touches a unit. Enemies take Effect1 (+ Coefficient x ability
-- power) of NamiR, hop for 0.5 s (NamiRWaveStun) and are slowed by Effect4 percent. The slow lasts the distance the wave has run divided by
-- 500, between 2 and 4 s (fitted on 150 touches of Riot's replays; the wiki gives the two bounds). Allied champions, Nami first, get
-- Surging Tides. With the skin Koi Nami the effect has its own name, preloaded by the client's stub of this spell (never seen in a replay:
-- it takes the place of the plain one, as with Riot's other skins).
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBIf, Params = { Src1Var = "Target", Src2Var = "Owner", CompareOp = CO_SAME_TEAM }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_HERO }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiPassiveDebuff",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "NamiR", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "NamiR" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBGetSpellEffect, Params = { DestVar = "SlowPercent", Effect = 4, SpellName = "NamiR", LevelVar = "Level" } },
    { Function = BBDistanceBetweenObjectAndPoint, Params = { ObjectVar = "Target", PointVar = "NamiRFrom", PointVarTable = "CharVars",
        DestVar = "Run" } },
    { Function = BBMath, Params = { Src1Var = "Run", Src1Value = 0, Src2Value = 500, DestVar = "SlowTime", MathOp = MO_DIVIDE } },
    { Function = BBMath, Params = { Src1Var = "SlowTime", Src1Value = 0, Src2Value = 2, DestVar = "SlowTime", MathOp = MO_MAX } },
    { Function = BBMath, Params = { Src1Var = "SlowTime", Src1Value = 0, Src2Value = 4, DestVar = "SlowTime", MathOp = MO_MIN } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
    { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
    { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_R_Koi_tar.troy", BindObjectVar = "Target",
          BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", TargetBoneName = "C_BUFFBONE_GLB_CENTER_LOC", Flags = 0,
          SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
          FacesTarget = false, TargetPosVar = "Owner" } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_R_tar.troy", BindObjectVar = "Target",
          BoneName = "C_BUFFBONE_GLB_CENTER_LOC", TargetObjectVar = "Nothing", TargetBoneName = "C_BUFFBONE_GLB_CENTER_LOC", Flags = 0,
          SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
          FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
          FacesTarget = false, TargetPosVar = "Owner" } },
    } },
    { Function = BBMath, Params = { Src1Var = "SlowPercent", Src1Value = 0, Src2Value = -0.01, DestVar = "MoveSpeedMod",
        DestVarTable = "NextBuffVars", MathOp = MO_MULTIPLY } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiRWaveSlow",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Slow, MaxStack = 1, NumberOfStacks = 1, Duration = 0,
        DurationVar = "SlowTime", BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = true, IsHiddenOnClient = false } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "NamiRWaveStun",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Knockup, MaxStack = 1, NumberOfStacks = 1,
        Duration = 0.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}

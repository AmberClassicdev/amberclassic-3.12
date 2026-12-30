-- NOT RETAIL: written for Amberline (150/scripts/README.md). Aqua Prison lands: enemies within NamiQ's CastRadius take Effect1 (+
-- Coefficient x ability power) and are held by NamiQDebuff; allied champions there get Surging Tides (the client stub loads
-- NamiPassiveDebuff here). Riot sends it as a cast of its own with 0.5 s (162 of 162). With the skin Koi Nami the effect has its own name,
-- preloaded by the client's stub of this spell (never seen in a replay: it takes the place of the plain one, as with Riot's other skins).
ChildCastAnswer312 = 1
TargetExecuteBuildingBlocks = {
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "LandPos" } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Radius", DataField = "CastRadius", SpellName = "NamiQ" } },
  { Function = BBGetSkinID, Params = { UnitVar = "Owner", SkinIDVar = "Skin" } },
  { Function = BBIf, Params = { Src1Var = "Skin", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_Koi_Q_tar_ground.troy", BindObjectVar = "Nothing", PosVar = "LandPos", PosHeight312 = 100,
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBElse, Params = {}, SubBlocks = {
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_Q_tar_ground.troy", BindObjectVar = "Nothing", PosVar = "LandPos", PosHeight312 = 100,
        TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
  } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "NamiQ", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "NamiQ" } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "LandPos", Range = 0, RangeVar = "Radius",
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBBreakSpellShields, Params = { TargetVar = "Unit" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "Nami_Q_tar.troy", BindObjectVar = "Unit", TargetObjectVar = "Unit",
        Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN,
        FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
        FacesTarget = false } },
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "NamiQDebuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Stun, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1.75, BuffVarsTable = "NextBuffVars", TickRate = 0.05, CanMitigateDuration = true, IsHiddenOnClient = false } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Unit", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
        SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "LandPos", Range = 0, RangeVar = "Radius",
      Flags = "AffectFriends AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBSpellBuffAdd, Params = { TargetVar = "Unit", AttackerVar = "Owner", BuffName = "NamiPassiveDebuff",
        BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Haste, MaxStack = 1, NumberOfStacks = 1,
        Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
  } },
}

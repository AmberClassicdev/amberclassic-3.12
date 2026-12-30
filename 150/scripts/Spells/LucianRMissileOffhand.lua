-- NOT RETAIL: written for Amberline (150/scripts/README.md). A shot of The Culling on the first enemy it meets: Effect2 of LucianR (+
-- Coefficient x ability power + Coefficient2 x bonus attack damage), four times that on minions, not on monsters (tooltip, wiki). The spark
-- is 100 units before the unit (RiotZed, 4.17 replays). Each hit shows Lucian to the other side: 125 around him for 0.25 s (Riot, 281 of
-- 284 hits).
TargetExecuteBuildingBlocks = {
  { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 3, SpellbookType = SPELLBOOK_CHAMPION,
      SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
  { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 2, SpellName = "LucianR", LevelVar = "Level" } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "LucianR" } },
  { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
  { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
      DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
      MathOp = MO_ADD } },
  { Function = BBGetSpellCoefficient, Params = { DestVar = "ADPart", Coefficient = 2, SpellName = "LucianR" } },
  { Function = BBGetStat, Params = { Stat = GetFlatPhysicalDamageMod, TargetVar = "Owner", DestVar = "Bonus" } },
  { Function = BBMath, Params = { Src1Var = "Bonus", Src1Value = 0, Src2Var = "ADPart", Src2Value = 0, DestVar = "Bonus",
      MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "Bonus", Src2Value = 0, DestVar = "Damage", MathOp = MO_ADD } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_HERO }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "UnitTeam" } },
    { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Value = 4, DestVar = "Damage", MathOp = MO_MULTIPLY } },
    } },
  } },
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "There" } },
  -- Riot: the spark is on the shot's own line and 100 below it (Lucian_R_tar, 220 of 225 in the 3.11 and 3.12 replays).
  { Function = BBOffsetPosition312, Params = { PosVar = "MissilePosition", FromVar = "LucianRFrom", FromVarTable = "CharVars", ToVar = "LucianRTo",
      ToVarTable = "CharVars", Along = -100, Side = 0, Raise = -100, ResultVar = "Spark" } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Lucian_R_tar.troy", BindObjectVar = "Nothing", PosVar = "Spark",
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBGetTeamID, Params = { TargetVar = "Target", DestVar = "FoeTeam" } },
  { Function = BBAddUnitPerceptionBubble, Params = { TeamVar = "FoeTeam", Radius = 125, TargetVar = "Attacker", Duration = 0.25,
      SpecificUnitsClientOnlyVar = "Nothing", RevealSpecificUnitOnlyVar = "Nothing", RevealSteath = false, BubbleIDVar = "Sight312" } },
  { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
      DamageVar = "Damage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELLAOE, PercentOfAttack = 1,
      SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
}

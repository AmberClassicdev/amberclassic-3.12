-- NOT RETAIL. ItemHurricaneJinxAttack, a bolt of Runaan's Hurricane that leaves with a rocket of Jinx (3.12 client text: 10 + half the
-- attack damage, physical, with on-hit effects). Riot's 3.12 replays: it bursts, the units within 250 of its target take the same damage
-- (36 bursts, the farthest unit at 248), with Jinx_Hurricane_Tar at the point and Jinx_Hurricane_Tar_Unit on each unit. It does not strike
-- critically, and what only the next attack carries (Spellblade, Static Charges, Cleave) stays with the attack itself (wiki, 2013).
DoesntBreakShields = true
DoesntTriggerSpellCasts = true
NotSingleTargetSpell = false
IsDamagingSpell = true
TargetExecuteBuildingBlocks = {
  { Function = BBGetUnitPosition, Params = { UnitVar = "Target", PositionVar = "There" } },
  { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "TeamID" } },
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBMath, Params = { Src1Var = "TotalAD", Src1Value = 0, Src2Value = 0.5, DestVar = "Bolt", MathOp = MO_MULTIPLY } },
  { Function = BBMath, Params = { Src1Var = "Bolt", Src1Value = 0, Src2Value = 10, DestVar = "Bolt", MathOp = MO_ADD } },
  { Function = BBSetVarInTable, Params = { DestVar = "BoltHit", DestVarTable = "CharVars", SrcValue = true } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "Bolt", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true, PlainAttack312 = true } },
  { Function = BBSetVarInTable, Params = { DestVar = "BoltHit", DestVarTable = "CharVars", SrcValue = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Hurricane_Tar_Unit.troy", BindObjectVar = "Target",
      TargetObjectVar = "Target", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Hurricane_Tar.troy", BindObjectVar = "Nothing", PosVar = "There", PosHeight312 = 100,
      TargetObjectVar = "Nothing", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
      FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
      FollowsGroundTilt = false, FacesTarget = false } },
  { Function = BBForEachUnitInTargetArea, Params = { AttackerVar = "Owner", CenterVar = "There", Range = 250,
      Flags = "AffectEnemies AffectNeutral AffectMinions AffectHeroes ", IteratorVar = "Unit", InclusiveBuffFilter = true }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Unit", Src2Var = "Target", CompareOp = CO_NOT_EQUAL }, SubBlocks = {
      { Function = BBSpellEffectCreate, Params = { EffectName = "Jinx_Hurricane_Tar_Unit.troy", BindObjectVar = "Unit",
          TargetObjectVar = "Unit", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
          FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
          FollowsGroundTilt = false, FacesTarget = false } },
      { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Unit", Damage = 0,
          DamageVar = "Bolt", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_PROC, PercentOfAttack = 1, SpellDamageRatio = 0,
          PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = true } },
    } },
  } },
}

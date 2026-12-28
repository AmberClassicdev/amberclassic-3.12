-- NOT RETAIL. ZephyrsLamentBurn, the burn of Liandry's Torment (3.12): six parts, one each half second, of 1% of the current health, 2% if
-- the unit's movement is impaired at that moment (wiki, 2013); 50 at most against a monster.
DoesntTriggerSpellCasts = false
NotSingleTargetSpell = true
PersistsThroughDeath = true
NonDispellable = true
OnBuffActivateBuildingBlocks = {
  { Function = BBSpellEffectCreate, Params = { EffectName = "brandblaze_hotfoot.troy", BindObjectVar = "Owner",
      BoneName = "R_Buffbone_Glb_Foot_Loc", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fire", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "brandblaze_hotfoot.troy", BindObjectVar = "Owner",
      BoneName = "L_Buffbone_Glb_Foot_Loc", TargetObjectVar = "Owner", Flags = 0, EffectIDVar = "Fire2", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "brandfiremark.troy", BindObjectVar = "Owner", TargetObjectVar = "Owner",
      Flags = 0, EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN,
      UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false,
      FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fire", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fire2", EffectIDVarTable = "InstanceVars" } },
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Mark", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 0.5, TrackTimeVar = "LastBurn",
      TrackTimeVarTable = "InstanceVars", ExecuteImmediately = true }, SubBlocks = {
    { Function = BBGetPAROrHealth, Params = { DestVar = "Health", OwnerVar = "Owner", Function = GetHealth, PARType = PAR_MANA } },
    { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.01 } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Slow }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.02 } },
    } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Stun }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.02 } },
    } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Snare }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.02 } },
    } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Suppression }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.02 } },
    } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Taunt }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.02 } },
    } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Owner", BuffType = BUFF_Fear }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Rate", SrcValue = 0.02 } },
    } },
    { Function = BBMath, Params = { Src1Var = "Health", Src1Value = 0, Src2Var = "Rate", Src2Value = 0, DestVar = "Burn",
        MathOp = MO_MULTIPLY } },
    { Function = BBGetTeamID, Params = { TargetVar = "Owner", DestVar = "UnitTeam" } },
    { Function = BBIf, Params = { Src1Var = "UnitTeam", Value2 = TEAM_NEUTRAL, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBMath, Params = { Src1Var = "Burn", Src1Value = 0, Src2Value = 50, DestVar = "Burn", MathOp = MO_MIN } },
    } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner", Damage = 0,
        DamageVar = "Burn", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_PERIODIC, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}

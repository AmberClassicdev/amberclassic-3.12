-- NOT RETAIL. ItemLizardDoT, the burn of Spirit of the Elder Lizard (3.12): the item's true damage over 3 seconds, a third each second.
-- Riot's 3.12 replays: buff of 3.1 seconds, renewed by a new hit; effect Item_SpiritoftheElderLizard_Buf.
AutoBuffActivateEffect = "Cape_neg_buf.troy"
OnBuffActivateBuildingBlocks = {
  { Function = BBRequireVar, Params = { RequiredVar = "Burn", RequiredVarTable = "InstanceVars" } },
  { Function = BBMath, Params = { Src1Var = "Burn", Src1VarTable = "InstanceVars", Src1Value = 0, Src2Value = 3, DestVar = "Tick",
      DestVarTable = "InstanceVars", MathOp = MO_DIVIDE } },
  { Function = BBSpellEffectCreate, Params = { EffectName = "item_spiritoftheelderlizard_buf.troy", BindObjectVar = "Owner",
      TargetObjectVar = "Nothing", Flags = 0, EffectIDVar = "Fire", EffectIDVarTable = "InstanceVars", SpecificUnitOnlyVar = "Nothing",
      SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID",
      FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true, FollowsGroundTilt = false, FacesTarget = false } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBSpellEffectRemove, Params = { EffectIDVar = "Fire", EffectIDVarTable = "InstanceVars" } },
}
BuffOnUpdateActionsBuildingBlocks = {
  { Function = BBExecutePeriodically, Params = { TimeBetweenExecutions = 1, TrackTimeVar = "LastBurn", TrackTimeVarTable = "InstanceVars",
      ExecuteImmediately = false }, SubBlocks = {
    { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner", Damage = 0,
        DamageVar = "Tick", DamageVarTable = "InstanceVars", DamageType = TRUE_DAMAGE, SourceDamageType = DAMAGESOURCE_PERIODIC,
        PercentOfAttack = 1, SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  } },
}

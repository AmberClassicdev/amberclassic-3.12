-- NOT RETAIL: written for Amberline (150/scripts/README.md). Double Strike's attack: a full hit, then a second one of half his attack
-- damage (Riot = the 3.12 replays (two games with Master Yi). 91.7 then 45.9, 0.24 s later, on a buff update). Both count as attacks, with
-- their on-hit effects; the second rolls its own critical strike, though not on a turret (3.5 notes), does nothing while he is blinded
-- (3.10a notes) and is the first hit of the next count.
TargetExecuteBuildingBlocks = {
  { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Owner", DestVar = "TotalAD" } },
  { Function = BBApplyDamage, Params = { TargetVar = "Target", AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", Damage = 0,
      DamageVar = "TotalAD", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1,
      SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBSpellBuffRemove, Params = { TargetVar = "Attacker", AttackerVar = "Attacker", BuffName = "DoubleStrike",
      ResetDuration = 0 } },
  { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "MasterYiDoubleStrike",
      BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
      Duration = 0.1, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = true } },
}
OnBuffDeactivateBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
    { Function = BBGetTeamID, Params = { TargetVar = "Attacker", DestVar = "TeamID" } },
    { Function = BBSpellEffectCreate, Params = { EffectName = "MasterYi_Base_P_tar.troy", BindObjectVar = "Owner",
        TargetObjectVar = "Owner", Flags = 0, SpecificUnitOnlyVar = "Nothing", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false,
        FOWTeam = TEAM_UNKNOWN, FOWTeamOverrideVar = "TeamID", FOWVisibilityRadius = 10, SendIfOnScreenOrDiscard = true,
        FollowsGroundTilt = false, FacesTarget = false } },
    { Function = BBGetTotalAttackDamage, Params = { TargetVar = "Attacker", DestVar = "Half" } },
    { Function = BBMath, Params = { Src1Var = "Half", Src1Value = 0, Src2Value = 0.5, DestVar = "Half", MathOp = MO_MULTIPLY } },
    { Function = BBGetStat, Params = { Stat = GetFlatCritChanceMod, TargetVar = "Attacker", DestVar = "CritChance" } },
    { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Normal } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBIf, Params = { Src1Var = "CritChance", CompareOp = CO_RANDOM_CHANCE_LESS_THAN }, SubBlocks = {
        { Function = BBSetVarInTable, Params = { DestVar = "HitResult", SrcValue = HIT_Critical } },
      } },
    } },
    { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 1 } },
    { Function = BBIfHasBuffOfType, Params = { TargetVar = "Attacker", BuffType = BUFF_Blind }, SubBlocks = {
      { Function = BBSetVarInTable, Params = { DestVar = "Lands", SrcValue = 0 } },
    } },
    { Function = BBIf, Params = { Src1Var = "Lands", Value2 = 1, CompareOp = CO_EQUAL }, SubBlocks = {
      { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Owner",
          Damage = 0, DamageVar = "Half", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1,
          SpellDamageRatio = 0, PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    } },
  } },
}

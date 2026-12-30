-- UdyrSpiritBearAttack. Spirit Guard Udyr (skin 3) at rank 5 of the stance: the same attack under this name (19 in the 3.11 replays).
-- NOT RETAIL: the 3.12 client ships this script empty.
TargetExecuteBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "BaseDamage" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "BaseDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_TURRET }, SubBlocks = {
      { Function = BBIfHasBuff, Params = { OwnerVar = "Target", AttackerVar = "Attacker", BuffName = "UdyrBearStunCheck" }, SubBlocks = {} },
      { Function = BBElse, Params = {}, SubBlocks = {
        { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Attacker", BuffName = "UdyrBearStunCheck",
            BuffAddType = BUFF_RENEW_EXISTING, StacksExclusive = true, BuffType = BUFF_CombatEnchancer, MaxStack = 1, NumberOfStacks = 1, Duration = 5,
            BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
        { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
        { Function = BBApplyStun, Params = { AttackerVar = "Attacker", TargetVar = "Target", Duration = 1 } },
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Target", EffectName = "udyr_spirit_bear_slam.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Target", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      } },
    } },
  } },
}

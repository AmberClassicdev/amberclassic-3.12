-- Spirit Guard Udyr (skin 3), Bear Stance: the attack that will stun (UdyrBearStance.lua picks it), 48 attacks in a replay of 3.11 (37f85301).
-- NOT RETAIL: the 3.12 client ships this script empty. Same hit as the plain attack of the stance (its patched 1.0.0.132 script).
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
        { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spiritguard_audio_bearstunattack.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
      } },
    } },
  } },
}

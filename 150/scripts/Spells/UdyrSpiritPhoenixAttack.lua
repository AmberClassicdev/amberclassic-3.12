-- Spirit Guard Udyr (skin 3), Phoenix Stance: the attack that breathes fire (UdyrPhoenixStance.lua picks it), 2 attacks in a replay of 3.11 (37f85301).
-- NOT RETAIL: the 3.12 client ships this script empty. Same hit as the plain attack of the stance (its patched 1.0.0.132 script).
TargetExecuteBuildingBlocks = {
  { Function = BBGetStat, Params = { Stat = GetBaseAttackDamage, TargetVar = "Owner", DestVar = "BaseDamage" } },
  { Function = BBApplyDamage, Params = { AttackerVar = "Attacker", CallForHelpAttackerVar = "Attacker", TargetVar = "Target", Damage = 0,
      DamageVar = "BaseDamage", DamageType = PHYSICAL_DAMAGE, SourceDamageType = DAMAGESOURCE_ATTACK, PercentOfAttack = 1, SpellDamageRatio = 0,
      PhysicalDamageRatio = 1, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
  { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_TYPE_AI }, SubBlocks = {
    { Function = BBGetUnitPosition, Params = { UnitVar = "Owner", PositionVar = "UdyrPos312" } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 200, OffsetAngle = 0, PositionVar = "BreathPos312" } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Nothing", EffectName = "udyr_phoenixbreath_cas.troy", Flags = 0, EffectIDVar = "Fx312",
        BoneName = "C_BuffBone_Glb_Layout_Loc", TargetObjectVar = "Nothing", PosVar = "UdyrPos312", TargetPosVar = "BreathPos312",
        OrientTowardsVar = "BreathPos312", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0,
        SendIfOnScreenOrDiscard = false } },
    { Function = BBSpellEffectCreate, Params = { BindObjectVar = "Owner", EffectName = "udyr_spiritguard_audio_phoenixbreathattack.troy", Flags = 0, EffectIDVar = "Fx312", TargetObjectVar = "Owner", SpecificTeamOnly = TEAM_UNKNOWN, UseSpecificUnit = false, FOWTeam = TEAM_UNKNOWN, FOWVisibilityRadius = 0, SendIfOnScreenOrDiscard = false } },
    { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 400, OffsetAngle = 0, PositionVar = "TargetPos" } },
    { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "TargetPos", EndPosVar = "TargetPos", OverrideCastPosition = false,
        SlotNumber = 0, SlotType = ExtraSlots, OverrideForceLevel = 1, OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false,
        ForceCastingOrChannelling = false, UpdateAutoAttackTimer = false } },
    { Function = BBSetVarInTable, Params = { DestVar = "Count", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBSetBuffCounter312, Params = { TargetVar = "Owner", BuffName = "UdyrPhoenixStance", Counter = 0, CounterVar = "Count", CounterVarTable = "CharVars" } },
  } },
}

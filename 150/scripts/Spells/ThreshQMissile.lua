-- NOT RETAIL: written for Amberline (150/scripts/README.md). Death Sentence's scythe. ThreshQPullMissile, which it launches on a hit, only
-- shows the chain.
TargetExecuteBuildingBlocks = {
  { Function = BBDestroyMissile, Params = { MissileIDVar = "MissileNetworkID" } },
  { Function = BBIf, Params = { Src1Var = "ThreshQStruck", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "ThreshQStruck", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQSelfRoot", ResetDuration = 0 } },
    { Function = BBBreakSpellShields, Params = { TargetVar = "Target" } },
    { Function = BBGetSlotSpellInfo, Params = { DestVar = "Level", SpellSlotValue = 0, SpellbookType = SPELLBOOK_CHAMPION,
        SlotType = SpellSlots, OwnerVar = "Owner", Function = GetSlotSpellLevel } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Damage", Effect = 1, SpellName = "ThreshQ", LevelVar = "Level" } },
    { Function = BBGetSpellCoefficient, Params = { DestVar = "ScalingRatio", Coefficient = 1, SpellName = "ThreshQ" } },
    { Function = BBGetStat, Params = { Stat = GetFlatMagicDamageMod, TargetVar = "Owner", DestVar = "ScalingStat" } },
    { Function = BBMath, Params = { Src1Var = "ScalingStat", Src1Value = 0, Src2Var = "ScalingRatio", Src2Value = 0,
        DestVar = "ScalingBonus", MathOp = MO_MULTIPLY } },
    { Function = BBMath, Params = { Src1Var = "Damage", Src1Value = 0, Src2Var = "ScalingBonus", Src2Value = 0, DestVar = "Damage",
        MathOp = MO_ADD } },
    { Function = BBGetSpellEffect, Params = { DestVar = "Back", Effect = 4, SpellName = "ThreshQ", LevelVar = "Level" } },
    { Function = BBMath, Params = { Src1Var = "ThreshQReady", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Back", Src2Value = 0,
        DestVar = "ThreshQReady", DestVarTable = "CharVars", MathOp = MO_SUBTRACT } },
    { Function = BBApplyDamage, Params = { AttackerVar = "Owner", CallForHelpAttackerVar = "Owner", TargetVar = "Target", Damage = 0,
        DamageVar = "Damage", DamageType = MAGIC_DAMAGE, SourceDamageType = DAMAGESOURCE_SPELL, PercentOfAttack = 1, SpellDamageRatio = 0,
        PhysicalDamageRatio = 0, IgnoreDamageIncreaseMods = false, IgnoreDamageCrit = false } },
    { Function = BBIf, Params = { Src1Var = "Target", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Target", AttackerVar = "Owner", BuffName = "ThreshQ",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Stun, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0.03, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBSetVarInTable, Params = { DestVar = "ThreshQPrey", DestVarTable = "CharVars", SrcVar = "Target" } },
      { Function = BBSpellBuffAdd, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQHeld",
          BuffAddType = BUFF_REPLACE_EXISTING, StacksExclusive = true, BuffType = BUFF_Internal, MaxStack = 1, NumberOfStacks = 1,
          Duration = 1.5, BuffVarsTable = "NextBuffVars", TickRate = 0, CanMitigateDuration = false, IsHiddenOnClient = false } },
      { Function = BBGetPointByUnitFacingOffset, Params = { UnitVar = "Owner", Distance = 2000, OffsetAngle = 0, PositionVar = "Far" } },
      { Function = BBSpellCast, Params = { CasterVar = "Owner", TargetVar = "Nothing", PosVar = "Far", EndPosVar = "Far",
          OverrideCastPosition = false, SlotNumber = 1, SlotType = ExtraSlots, OverrideForceLevel = 0, OverrideForceLevelVar = "Level",
          OverrideCoolDownCheck = true, FireWithoutCasting = true, UseAutoAttackSpell = false, ForceCastingOrChannelling = false,
          UpdateAutoAttackTimer = false } },
    } },
    { Function = BBElse, Params = {}, SubBlocks = {
      { Function = BBGetGameTime, Params = { SecondsVar = "Now" } },
      { Function = BBMath, Params = { Src1Var = "ThreshQReady", Src1VarTable = "CharVars", Src1Value = 0, Src2Var = "Now", Src2Value = 0,
          DestVar = "Left", MathOp = MO_SUBTRACT } },
      { Function = BBMath, Params = { Src1Var = "Left", Src1Value = 0, Src2Value = 0, DestVar = "Left", MathOp = MO_MAX } },
      { Function = BBSetSlotSpellCooldownTimeVer2, Params = { OwnerVar = "Owner", SpellbookType = SPELLBOOK_CHAMPION,
          SlotType = SpellSlots, SlotNumber = 0, Src = 0, SrcVar = "Left", BroadcastEvent = false } },
    } },
  } },
}
SpellOnMissileEndBuildingBlocks = {
  { Function = BBIf, Params = { Src1Var = "ThreshQStruck", Src1VarTable = "CharVars", Value2 = 0, CompareOp = CO_EQUAL }, SubBlocks = {
    { Function = BBSetVarInTable, Params = { DestVar = "ThreshQStruck", DestVarTable = "CharVars", SrcValue = 1 } },
    { Function = BBSpellBuffRemove, Params = { TargetVar = "Owner", AttackerVar = "Owner", BuffName = "ThreshQSelfRoot", ResetDuration = 0 } },
    { Function = BBIf, Params = { Src1Var = "Owner", CompareOp = CO_IS_NOT_DEAD }, SubBlocks = {
      { Function = BBPlayAnimation, Params = { AnimationName = "Spell1_OUT", ScaleTime = 0, TargetVar = "Owner", Loop = false,
          Blend = true, Lock = false } },
    } },
  } },
}
